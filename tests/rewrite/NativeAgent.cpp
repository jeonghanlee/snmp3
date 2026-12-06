#include <net-snmp/net-snmp-config.h>
#include <net-snmp/net-snmp-includes.h>
#include <net-snmp/agent/net-snmp-agent-includes.h>
#include <net-snmp/library/snmpv3.h>
#include <sys/stat.h>
#include <fcntl.h>
#include <unistd.h>
#include <csignal>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <array>
#include <memory>
#include <limits>
#include <sstream>
#include <stdexcept>
#include <string>
#include <vector>

namespace {
constexpr size_t ConfigLimit = 65536;
constexpr unsigned FirstPort = 1024;
constexpr unsigned LastPort = 65535;
constexpr size_t ContextCount = 3;
constexpr size_t ScalarCount = 27;
// One column of integer instances, 1.3.6.1.4.1.53864.5.<row>, for the tests of table reads. The value of a row is
// 1000 plus its number; SNMP3_FIXTURE_COLUMN_GAP names one row that the agent leaves out.
// SNMP3_FIXTURE_MAX_MESSAGE_SIZE gives snmpEngineMaxMessageSize.0 (SNMP-FRAMEWORK-MIB) that value; without it the agent
// answers No Such Object for the object, as a unit does that does not show it.
constexpr unsigned ColumnRows = 24;
const std::array<unsigned char, 8> Engine = {{0x80, 0, 0, 0, 1, 2, 3, 4}};
const char* Contexts[ContextCount] = {"", "alpha", "beta"};
volatile sig_atomic_t Running = 1;
void stop(int) { Running = 0; }
struct FreeVar {
    void operator()(netsnmp_variable_list* p) const { snmp_free_varbind(p); }
};
using Var = std::unique_ptr<netsnmp_variable_list, FreeVar>;
struct Cell {
    Var value, undo;
    unsigned index;
    unsigned context;
    bool external = false;
    std::vector<oid> object;
};
std::array<Cell, ContextCount * ScalarCount> Cells;
std::vector<std::unique_ptr<Cell>> ExternalCells;
std::vector<std::unique_ptr<Cell>> ColumnCells;

std::string privateConfig(const char* path)
{
    const int fd = open(path, O_RDONLY | O_CLOEXEC | O_NOFOLLOW | O_NONBLOCK);
    if (fd < 0) throw std::runtime_error("fixture configuration open failed");
    struct stat st;
    if (fstat(fd, &st) || !S_ISREG(st.st_mode) || st.st_uid != geteuid() ||
        (st.st_mode & 077) || st.st_size <= 0 || st.st_size > static_cast<off_t>(ConfigLimit)) {
        close(fd);
        throw std::runtime_error("fixture configuration permissions rejected");
    }
    std::string text(static_cast<size_t>(st.st_size), '\0');
    size_t position = 0;
    while (position < text.size()) {
        const ssize_t count = read(fd, &text[position], text.size() - position);
        if (count < 0 && errno == EINTR) continue;
        if (count <= 0) { close(fd); throw std::runtime_error("fixture configuration read failed"); }
        position += static_cast<size_t>(count);
    }
    close(fd);
    if (text.find('\0') != std::string::npos)
        throw std::runtime_error("fixture configuration contains NUL");
    return text;
}

// External objects use exact instance OIDs and values exported from an outer fixture.
// Rows contain a numeric OID, an ASN.1 tag and a decimal integer or hexadecimal octets.
void externalObjects(const char* path)
{
    std::istringstream input(privateConfig(path));
    std::string line;
    while (std::getline(input, line)) {
        std::istringstream row(line);
        std::string name, text, extra;
        unsigned tag;
        if (!(row >> name >> tag >> text) || row >> extra)
            throw std::runtime_error("fixture object row invalid");
        std::unique_ptr<Cell> cell(new Cell);
        cell->external = true;
        cell->index = static_cast<unsigned>(ExternalCells.size() + 1);
        cell->context = 0;
        oid object[MAX_OID_LEN];
        size_t length = MAX_OID_LEN;
        if (name.find("1.3.6.1.4.1.318.") != 0 ||
            !read_objid(name.c_str(), object, &length))
            throw std::runtime_error("fixture object OID invalid");
        cell->object.assign(object, object + length);
        for (const auto& prior : ExternalCells)
            if (prior->object == cell->object)
                throw std::runtime_error("fixture object OID duplicate");
        netsnmp_variable_list* variable = nullptr;
        if (tag == ASN_INTEGER || tag == ASN_GAUGE) {
            size_t used = 0;
            const long number = std::stol(text, &used);
            if (used != text.size()) throw std::runtime_error("fixture integer invalid");
            snmp_varlist_add_variable(&variable, nullptr, 0, static_cast<u_char>(tag),
                reinterpret_cast<const unsigned char*>(&number), sizeof(number));
        } else if (tag == ASN_OCTET_STR) {
            std::vector<unsigned char> bytes;
            if (text.size() % 2) throw std::runtime_error("fixture octets invalid");
            for (size_t i = 0; i < text.size(); i += 2) {
                size_t used = 0;
                const auto byte = std::stoul(text.substr(i, 2), &used, 16);
                if (used != 2) throw std::runtime_error("fixture octets invalid");
                bytes.push_back(static_cast<unsigned char>(byte));
            }
            snmp_varlist_add_variable(&variable, nullptr, 0, ASN_OCTET_STR, bytes.data(), bytes.size());
        } else {
            throw std::runtime_error("fixture object type invalid");
        }
        if (!variable) throw std::runtime_error("fixture object allocation failed");
        cell->value.reset(variable);
        ExternalCells.push_back(std::move(cell));
    }
    if (ExternalCells.empty()) throw std::runtime_error("fixture object inventory empty");
}

Var value(unsigned index, unsigned context)
{
    netsnmp_variable_list* result = nullptr;
    // SNMP3_FIXTURE_INTEGER replaces the base of the integer objects, so that an agent started again can hold
    // other values than the one before it.
    const char* base = std::getenv("SNMP3_FIXTURE_INTEGER");
    const long integer = (base ? std::strtol(base, nullptr, 10) : -123L) - static_cast<long>(context);
    const unsigned long unsignedValue = 0xffffffffUL;
    const counter64 wide = {index == 19 ? 0x80000000UL : 0xffffffffUL,
                            index == 19 ? 0UL : 0xffffffffUL};
    const unsigned char bytes[] = {'A', 0, 'B', 0xff, static_cast<unsigned char>(context)};
    const oid arcs[] = {1, 3, 6, 1, 4, 1, 53864};
    const unsigned char ip[] = {127, 0, 0, 1};
    const float single = index == 21 ? std::numeric_limits<float>::quiet_NaN() :
                         index == 22 ? std::numeric_limits<float>::infinity() :
                         index == 23 ? -std::numeric_limits<float>::infinity() : -2.25f;
    const double precise = index == 24 ? std::numeric_limits<double>::quiet_NaN() :
                           index == 25 ? std::numeric_limits<double>::infinity() :
                           index == 26 ? -std::numeric_limits<double>::infinity() : 1.0 / 3.0;
    const void* data = &integer;
    size_t length = sizeof(integer);
    unsigned char type = ASN_INTEGER;
    switch (index) {
    case 2: type = ASN_COUNTER; data = &unsignedValue; length = sizeof(unsignedValue); break;
    case 3: type = ASN_GAUGE; data = &unsignedValue; length = sizeof(unsignedValue); break;
    case 4: type = ASN_TIMETICKS; data = &unsignedValue; length = sizeof(unsignedValue); break;
    case 5: case 19: case 20: type = ASN_COUNTER64; data = &wide; length = sizeof(wide); break;
    case 6: case 27: type = ASN_OCTET_STR; data = bytes; length = sizeof(bytes); break;
    case 7: type = ASN_OBJECT_ID; data = arcs; length = sizeof(arcs); break;
    case 8: type = ASN_IPADDRESS; data = ip; length = sizeof(ip); break;
    case 9: case 21: case 22: case 23:
        type = ASN_OPAQUE_FLOAT; data = &single; length = sizeof(single); break;
    case 10: case 24: case 25: case 26:
        type = ASN_OPAQUE_DOUBLE; data = &precise; length = sizeof(precise); break;
    case 13: type = SNMP_NOSUCHOBJECT; data = nullptr; length = 0; break;
    case 14: type = SNMP_NOSUCHINSTANCE; data = nullptr; length = 0; break;
    case 15: type = SNMP_ENDOFMIBVIEW; data = nullptr; length = 0; break;
    }
    if (!snmp_varlist_add_variable(&result, nullptr, 0, type,
                                   static_cast<const unsigned char*>(data), length))
        throw std::runtime_error("fixture value allocation failed");
    if (index >= 16 && index <= 18) {
        const long boundary = index == 16 ? INT32_MIN : index == 17 ? INT32_MAX : LONG_MAX;
        snmp_set_var_typed_value(result, ASN_INTEGER,
                                reinterpret_cast<const unsigned char*>(&boundary), sizeof(boundary));
        std::printf("{\"event\":\"fixture_native_integer\",\"index\":%u,\"input\":%ld,"
                    "\"native_stored\":%ld,\"native_length\":%zu}\n",
                    index, boundary, *result->val.integer, result->val_len);
    }
    return Var(result);
}

// Records the value a SET stored: decimal for integer, counter and floating types, and
// length plus a bounded hex prefix for octets. No credential or configuration content is printed.
void recordStored(const Cell& cell)
{
    constexpr size_t PrefixBytes = 32;
    const auto& v = *cell.value;
    std::printf("{\"event\":\"agent_set_value\",\"index\":%u,\"context\":%u,\"type\":%u,", cell.index, cell.context, v.type);
    switch (v.type) {
    case ASN_INTEGER:
        std::printf("\"value\":\"%ld\"", *v.val.integer); break;
    case ASN_COUNTER: case ASN_GAUGE: case ASN_TIMETICKS:
        std::printf("\"value\":\"%lu\"", static_cast<unsigned long>(*v.val.integer) & 0xffffffffUL); break;
    case ASN_COUNTER64:
        std::printf("\"value\":\"%llu\"", (static_cast<unsigned long long>(v.val.counter64->high) << 32) |
                                           (v.val.counter64->low & 0xffffffffUL)); break;
    case ASN_OPAQUE_FLOAT:
        std::printf("\"value\":\"%.9g\"", static_cast<double>(*v.val.floatVal)); break;
    case ASN_OPAQUE_DOUBLE:
        std::printf("\"value\":\"%.17g\"", *v.val.doubleVal); break;
    default: {
        std::printf("\"length\":%zu,\"prefix_hex\":\"", v.val_len);
        for (size_t i = 0; i < v.val_len && i < PrefixBytes; ++i) std::printf("%02x", v.val.string[i]);
        std::printf("\"");
    }
    }
    std::printf("}\n");
}

int handle(netsnmp_mib_handler*, netsnmp_handler_registration* registration,
           netsnmp_agent_request_info* info, netsnmp_request_info* requests)
{
    auto& cell = *static_cast<Cell*>(registration->my_reg_void);
    for (auto* request = requests; request; request = request->next) {
        auto* variable = request->requestvb;
        switch (info->mode) {
        case MODE_GET:
            if (!cell.external && (cell.index == 11 || cell.index == 12)) {
                netsnmp_set_request_error(info, request,
                    cell.index == 11 ? SNMP_ERR_TOOBIG : SNMP_ERR_GENERR);
                break;
            }
            snmp_set_var_typed_value(variable, cell.value->type,
                                    cell.value->val.string, cell.value->val_len);
            break;
        case MODE_SET_RESERVE1:
            if (variable->type != cell.value->type)
                netsnmp_set_request_error(info, request, SNMP_ERR_WRONGTYPE);
            break;
        case MODE_SET_ACTION: {
            cell.undo.reset(snmp_clone_varbind(cell.value.get()));
            Var candidate(snmp_clone_varbind(variable));
            if (!cell.undo || !candidate) {
                netsnmp_set_request_error(info, request, SNMP_ERR_RESOURCEUNAVAILABLE);
            } else {
                cell.value = std::move(candidate);
            }
            break;
        }
        case MODE_SET_UNDO:
            if (cell.undo) cell.value = std::move(cell.undo);
            break;
        case MODE_SET_COMMIT:
            cell.undo.reset();
            recordStored(cell);
            break;
        case MODE_SET_FREE:
            cell.undo.reset();
            break;
        }
        const auto* pdu = info->asp ? info->asp->pdu : nullptr;
        std::printf("{\"event\":\"agent_handler\",\"mode\":%d,\"index\":%u,"
                    "\"context\":%u,\"type\":%u,\"length\":%zu,\"request_id\":%ld,"
                    "\"version\":%ld,\"security_level\":%d,\"command\":%d,\"msg_max_size\":%ld}\n",
                    info->mode, cell.index, cell.context, variable->type,
                    variable->val_len, pdu ? pdu->reqid : -1L,
                    pdu ? pdu->version : -1L, pdu ? pdu->securityLevel : -1, pdu ? pdu->command : -1,
                    pdu && pdu->version == SNMP_VERSION_3 ? static_cast<long>(pdu->msgMaxSize) : -1L);
    }
    return SNMP_ERR_NOERROR;
}
}

int main(int argc, char** argv)
{
    setvbuf(stdout, nullptr, _IOLBF, 0);
    if ((argc != 4 && argc != 5 && argc != 6) || (std::strcmp(argv[2], "4") && std::strcmp(argv[2], "6"))) {
        std::fprintf(stderr, "Usage: snmp3NativeAgent PORT FAMILY CONFIG [ENGINE_HEX [OBJECTS]]\n");
        return 2;
    }
    char* tail = nullptr;
    const unsigned long port = std::strtoul(argv[1], &tail, 10);
    if (!tail || *tail || port < FirstPort || port > LastPort) return 2;
    try {
        std::string config = privateConfig(argv[3]);
        std::vector<unsigned char> engine(Engine.begin(), Engine.end());
        if (argc >= 5) {
            const size_t length = std::strlen(argv[4]);
            if (length < 10 || length > 64 || length % 2)
                throw std::runtime_error("fixture engine argument invalid");
            engine.clear();
            for (size_t i = 0; i < length; i += 2) {
                char pair[] = {argv[4][i], argv[4][i + 1], 0};
                char* end;
                const unsigned long byte = std::strtoul(pair, &end, 16);
                if (*end || end != pair + 2) throw std::runtime_error("fixture engine argument invalid");
                engine.push_back(static_cast<unsigned char>(byte));
            }
        }
        const std::string address = std::string(argv[2][0] == '4' ? "udp:127.0.0.1:" : "udp6:[::1]:") + argv[1];
        netsnmp_ds_set_boolean(NETSNMP_DS_LIBRARY_ID, NETSNMP_DS_LIB_DONT_READ_CONFIGS, 1);
        netsnmp_ds_set_boolean(NETSNMP_DS_LIBRARY_ID, NETSNMP_DS_LIB_DONT_PERSIST_STATE, 1);
        netsnmp_ds_set_boolean(NETSNMP_DS_LIBRARY_ID, NETSNMP_DS_LIB_ALARM_DONT_USE_SIG, 1);
        netsnmp_ds_set_string(NETSNMP_DS_APPLICATION_ID, NETSNMP_DS_AGENT_PORTS, address.c_str());
        netsnmp_ds_set_boolean(NETSNMP_DS_APPLICATION_ID, NETSNMP_DS_AGENT_ROLE, 0);
        netsnmp_ds_set_boolean(NETSNMP_DS_APPLICATION_ID, NETSNMP_DS_AGENT_AGENTX_MASTER, 0);
        char excludedModules[] = "-smux";
        add_to_init_list(excludedModules);
        if (should_init("smux")) throw std::runtime_error("fixture SMUX exclusion failed");
        if (set_exact_engineID(engine.data(), engine.size()) != SNMPERR_SUCCESS)
            throw std::runtime_error("fixture engine setup failed");
        if (init_agent("snmpd")) throw std::runtime_error("fixture agent initialization failed");
        size_t start = 0;
        while (start < config.size()) {
            const size_t end = config.find('\n', start);
            std::string line = config.substr(start, end == std::string::npos ? end : end - start);
            if (!line.empty()) netsnmp_config_remember(&line[0]);
            if (end == std::string::npos) break;
            start = end + 1;
        }
        if (argc == 6) {
            externalObjects(argv[5]);
            for (const auto& cell : ExternalCells) {
                auto* reg = netsnmp_create_handler_registration("external-fixture", handle,
                    cell->object.data(), cell->object.size(), HANDLER_CAN_RONLY);
                if (!reg) throw std::runtime_error("fixture registration failed");
                reg->my_reg_void = cell.get();
                if (netsnmp_register_instance(reg) != MIB_REGISTERED_OK)
                    throw std::runtime_error("fixture instance registration failed");
            }
        }
        for (unsigned context = 0; argc != 6 && context < ContextCount; ++context) {
            for (unsigned index = 1; index <= ScalarCount; ++index) {
                auto& cell = Cells[context * ScalarCount + index - 1];
                cell.index = index;
                cell.context = context;
                cell.value = value(index, context);
                oid object[] = {1, 3, 6, 1, 4, 1, 53864, 4, index};
                auto* reg = netsnmp_create_handler_registration("native-fixture", handle,
                    object, OID_LENGTH(object), HANDLER_CAN_RWRITE);
                if (!reg) throw std::runtime_error("fixture registration failed");
                reg->my_reg_void = &cell;
                if (*Contexts[context]) reg->contextName = strdup(Contexts[context]);
                if (netsnmp_register_scalar(reg) != MIB_REGISTERED_OK)
                    throw std::runtime_error("fixture scalar registration failed");
            }
        }
        if (argc != 6) {
            const char* gapText = std::getenv("SNMP3_FIXTURE_COLUMN_GAP");
            const unsigned gap = gapText ? static_cast<unsigned>(std::strtoul(gapText, nullptr, 10)) : 0;
            for (unsigned row = 1; row <= ColumnRows; ++row) {
                if (row == gap) continue;
                std::unique_ptr<Cell> cell(new Cell);
                cell->index = 100 + row;
                cell->context = 0;
                const long number = 1000L + row;
                netsnmp_variable_list* variable = nullptr;
                snmp_varlist_add_variable(&variable, nullptr, 0, ASN_INTEGER,
                    reinterpret_cast<const unsigned char*>(&number), sizeof(number));
                if (!variable) throw std::runtime_error("fixture column allocation failed");
                cell->value.reset(variable);
                oid object[] = {1, 3, 6, 1, 4, 1, 53864, 5, row};
                auto* reg = netsnmp_create_handler_registration("column-fixture", handle,
                    object, OID_LENGTH(object), HANDLER_CAN_RONLY);
                if (!reg) throw std::runtime_error("fixture registration failed");
                reg->my_reg_void = cell.get();
                if (netsnmp_register_instance(reg) != MIB_REGISTERED_OK)
                    throw std::runtime_error("fixture column registration failed");
                ColumnCells.push_back(std::move(cell));
            }
        }
        if (argc != 6) {
            if (const char* sizeText = std::getenv("SNMP3_FIXTURE_MAX_MESSAGE_SIZE")) {
                char* end = nullptr;
                const long size = std::strtol(sizeText, &end, 10);
                if (!*sizeText || *end || size < 0 || size > 2147483647L)
                    throw std::runtime_error("fixture maximum message size invalid");
                std::unique_ptr<Cell> cell(new Cell);
                cell->index = 200;
                cell->context = 0;
                netsnmp_variable_list* variable = nullptr;
                snmp_varlist_add_variable(&variable, nullptr, 0, ASN_INTEGER,
                    reinterpret_cast<const unsigned char*>(&size), sizeof(size));
                if (!variable) throw std::runtime_error("fixture size allocation failed");
                cell->value.reset(variable);
                oid object[] = {1, 3, 6, 1, 6, 3, 10, 2, 1, 4, 0};
                auto* reg = netsnmp_create_handler_registration("engine-size-fixture", handle,
                    object, OID_LENGTH(object), HANDLER_CAN_RONLY);
                if (!reg) throw std::runtime_error("fixture registration failed");
                reg->my_reg_void = cell.get();
                if (netsnmp_register_instance(reg) != MIB_REGISTERED_OK)
                    throw std::runtime_error("fixture size registration failed");
                ColumnCells.push_back(std::move(cell));
            }
        }
        init_snmp("snmpd");
        // SNMP3_FIXTURE_ENGINE_BOOTS starts the engine with that boots value. The engine's own entry of the time
        // list was written at initialization and must carry the same value, or the agent checks requests against
        // one boots value and stamps its replies with another.
        if (const char* boots = std::getenv("SNMP3_FIXTURE_ENGINE_BOOTS")) {
            char* end = nullptr;
            const unsigned long wanted = std::strtoul(boots, &end, 10);
            if (!*boots || *end || wanted < 1 || wanted > 2147483646UL) throw std::runtime_error("fixture boots invalid");
            char text[16];
            std::snprintf(text, sizeof(text), "%lu", wanted - 1);
            engineBoots_conf("engineBoots", text);
            unsigned char self[MAX_ENGINEID_LENGTH];
            const size_t selfLength = snmpv3_get_engineID(self, sizeof(self));
            if (snmpv3_local_snmpEngineBoots() != wanted ||
                set_enginetime(self, selfLength, wanted, snmpv3_local_snmpEngineTime(), TRUE) != SNMPERR_SUCCESS)
                throw std::runtime_error("fixture boots override failed");
        }
        if (init_master_agent()) throw std::runtime_error("fixture bind failed");
        std::signal(SIGTERM, stop);
        std::signal(SIGINT, stop);
        setvbuf(stdout, nullptr, _IOLBF, 0);
        unsigned char resolved[MAX_ENGINEID_LENGTH];
        const size_t resolvedLength = snmpv3_get_engineID(resolved, sizeof(resolved));
        std::printf("{\"event\":\"agent_ready\",\"engine_id\":\"");
        for (size_t i = 0; i < resolvedLength; ++i) std::printf("%02x", resolved[i]);
        std::printf("\",\"boots\":%lu}\n", snmpv3_local_snmpEngineBoots());
        while (Running) agent_check_and_process(1);
        snmp_shutdown("snmpd");
        shutdown_agent();
        std::puts("{\"event\":\"agent_stopped\"}");
        return 0;
    } catch (const std::exception& error) {
        std::fprintf(stderr, "%s\n", error.what());
        return 1;
    }
}
