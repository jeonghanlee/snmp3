/* outlet_watch: read-only observer of one integer object of an outlet of a unit over one SNMPv3 session.
 * It polls the object every few milliseconds and prints one line "<wall time in ms since the epoch> <value>" for
 * the first reading and for every change, and "<wall time> error" when a reading fails. It sends no SET.
 * OBJECT is the numeric object identifier to read; without it the object is OUTLET_CMD_OID of the build, the
 * command object of outlet 8 (reads 1 for on, 2 for off) unless the build defines another. LABEL names the unit
 * for the caller and is not sent.
 * usage: outlet_watch LABEL PEER USER AUTH PRIV AUTHFILE PRIVFILE TIMEOUTMS SECONDS [OBJECT]
 * The tool prints only times and state codes. */
#include <net-snmp/net-snmp-config.h>
#include <net-snmp/net-snmp-includes.h>
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

#ifndef OUTLET_CMD_OID
#define OUTLET_CMD_OID "1.3.6.1.4.1.318.1.1.26.9.2.4.1.5.8"
#endif
#define POLL_US 20000
#define MAX_ARC 4294967295UL

static void *handle;
static oid cmd[MAX_OID_LEN];
static size_t cmdlen;

static double wall_ms(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_REALTIME, &ts);
    return ts.tv_sec * 1000.0 + ts.tv_nsec / 1e6;
}

static double mono_s(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec + ts.tv_nsec / 1e9;
}

static size_t slurp(const char *path, unsigned char *buf, size_t cap)
{
    FILE *f = fopen(path, "rb");
    size_t n;
    if (!f) { fprintf(stderr, "cannot open secret file\n"); exit(2); }
    n = fread(buf, 1, cap, f);
    fclose(f);
    while (n && (buf[n - 1] == '\n' || buf[n - 1] == '\r')) --n;
    return n;
}

/* Parses a numeric object identifier of dot-separated decimal arcs, each at most MAX_ARC; returns 0 for any other
 * text. */
static size_t parse_oid(const char *text, oid *out)
{
    size_t arcs = 0;
    unsigned long arc;
    char *end;
    const char *c = text;
    while (*c) {
        if (arcs == MAX_OID_LEN || *c < '0' || *c > '9') return 0;
        errno = 0;
        arc = strtoul(c, &end, 10);
        if (errno == ERANGE || arc > MAX_ARC) return 0;
        out[arcs++] = arc;
        c = end;
        if (*c == '.') { ++c; if (!*c) return 0; }
        else if (*c) return 0;
    }
    return arcs;
}

static int get_int(long *value)
{
    netsnmp_pdu *p = snmp_pdu_create(SNMP_MSG_GET), *r = NULL;
    int st;
    snmp_add_null_var(p, cmd, cmdlen);
    st = snmp_sess_synch_response(handle, p, &r);
    if (st != STAT_SUCCESS || !r) { if (r) snmp_free_pdu(r); return -1; }
    if (r->errstat != SNMP_ERR_NOERROR || !r->variables || r->variables->type != ASN_INTEGER) { snmp_free_pdu(r); return -1; }
    *value = *r->variables->val.integer;
    snmp_free_pdu(r);
    return 0;
}

int main(int argc, char **argv)
{
    static unsigned char auth[256], priv[256];
    size_t alen, plen;
    netsnmp_session sess;
    long state, last = -1;
    int failing = 0;
    double seconds, end;

    if (argc != 10 && argc != 11) {
        fprintf(stderr, "usage: outlet_watch LABEL PEER USER AUTH PRIV AUTHFILE PRIVFILE TIMEOUTMS SECONDS [OBJECT]\n");
        return 2;
    }
    seconds = strtod(argv[9], NULL);
    if (seconds <= 0 || seconds > 3600) { fprintf(stderr, "SECONDS must be above 0 and at most 3600\n"); return 2; }
    cmdlen = parse_oid(argc == 11 ? argv[10] : OUTLET_CMD_OID, cmd);
    if (cmdlen < 2) { fprintf(stderr, "OBJECT must be a numeric object identifier\n"); return 2; }
    alen = slurp(argv[6], auth, sizeof(auth));
    plen = slurp(argv[7], priv, sizeof(priv));
    netsnmp_ds_set_boolean(NETSNMP_DS_LIBRARY_ID, NETSNMP_DS_LIB_DONT_READ_CONFIGS, 1);
    netsnmp_ds_set_boolean(NETSNMP_DS_LIBRARY_ID, NETSNMP_DS_LIB_DONT_PERSIST_STATE, 1);
    netsnmp_ds_set_boolean(NETSNMP_DS_LIBRARY_ID, NETSNMP_DS_LIB_ALARM_DONT_USE_SIG, 1);
    init_snmp("outlet_watch");
    snmp_sess_init(&sess);
    sess.peername = argv[2];
    sess.version = SNMP_VERSION_3;
    sess.timeout = strtol(argv[8], NULL, 10) * 1000L;
    sess.retries = 0;
    sess.securityName = argv[3];
    sess.securityNameLen = strlen(argv[3]);
    sess.securityLevel = SNMP_SEC_LEVEL_AUTHPRIV;
    sess.securityAuthProto = !strcmp(argv[4], "MD5") ? usmHMACMD5AuthProtocol : usmHMACSHA1AuthProtocol;
    sess.securityAuthProtoLen = !strcmp(argv[4], "MD5") ? USM_AUTH_PROTO_MD5_LEN : USM_AUTH_PROTO_SHA_LEN;
    sess.securityAuthKeyLen = USM_AUTH_KU_LEN;
    if (generate_Ku(sess.securityAuthProto, sess.securityAuthProtoLen, auth, alen, sess.securityAuthKey, &sess.securityAuthKeyLen) != SNMPERR_SUCCESS) return 3;
    sess.securityPrivProto = !strcmp(argv[5], "DES") ? usmDESPrivProtocol : usmAESPrivProtocol;
    sess.securityPrivProtoLen = !strcmp(argv[5], "DES") ? USM_PRIV_PROTO_DES_LEN : USM_PRIV_PROTO_AES_LEN;
    sess.securityPrivKeyLen = USM_PRIV_KU_LEN;
    if (generate_Ku(sess.securityAuthProto, sess.securityAuthProtoLen, priv, plen, sess.securityPrivKey, &sess.securityPrivKeyLen) != SNMPERR_SUCCESS) return 3;
    handle = snmp_sess_open(&sess);
    if (!handle) { snmp_perror("snmp_sess_open"); return 4; }
    setvbuf(stdout, NULL, _IOLBF, 0);

    end = mono_s() + seconds;
    while (mono_s() < end) {
        if (get_int(&state) == 0) {
            failing = 0;
            if (state != last) { printf("%.0f %ld\n", wall_ms(), state); last = state; }
        } else if (!failing) {
            printf("%.0f error\n", wall_ms());
            failing = 1;
            last = -1;
        }
        usleep(POLL_US);
    }
    snmp_sess_close(handle);
    return 0;
}
