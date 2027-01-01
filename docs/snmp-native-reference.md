# Native result outcomes and value types

Every admitted native operation produces one terminal completion with one outcome. This page lists the outcomes, the value types, and the representation limits that the native transport applies.

## Scope

This page covers the result outcomes, the checks on responses, the value type contract, and the object identifier (OID) limits of the native transport.

**Out of scope:** the ownership and lifetime rules (see [Native SNMP transport](snmp-native-transport.md)); the steps that run the verification (see [Verify the native transport](snmp-native-verification.md)).

Abbreviations on this page: SNMP is the Simple Network Management Protocol.

## Outcomes of a native result

| Outcome | Meaning |
| --- | --- |
| Complete | Accepted response with owned positional values |
| Timeout | Native request exhausted its actual deadline and retries, and no unparsable reply was counted |
| OpenFailure | Local or native open failed; no application request admitted |
| SendFailure | Native send failed; the caller-owned PDU is released |
| SecurityFailure | Native security-error callback or real key-setup failure |
| ProtocolFailure | Response carries an SNMP error status and index |
| SecurityConflict | Process-pinned user-based security model (USM) material disagrees |
| CapabilityMismatch | Immutable catalogue disagrees with the actual native APIs |
| ResponseRejected | Response identity, position, tag, or storage is invalid |
| Cancelled | Session or owner closed with the request pending |
| InvalidRequest | Batch, binding, payload, or native representation is invalid |
| Unreadable | Native request timed out while the library counted a reply that it could not parse |

A result that a message of the unit ended carries `received`, the wall-clock time at which the callback of Net-SNMP began: a response, also one with an error status or one that is rejected, and a security report. A result without such a message carries no time.

Open and admission errors throw `NativeError`. Wrong credentials can produce a native timeout rather than SecurityFailure. A key-derivation failure counts as SecurityFailure only when a native call fails; a failed open does not prove it.

## A second send after a reply that cannot be parsed

Net-SNMP drops a reply that it cannot parse without a callback and counts it. Without another send, the request would wait for the timeout of the profile. When the count rises while a GET or GETBULK is pending, the module sends that request again at once.

- The module does this once for a request. When the second reply cannot be parsed either, the request waits for its timeout, and a retry of the profile that is left can still complete it. Without a reply that can be parsed, the request ends as `Unreadable` at its last timeout.
- The first send measures the time of the request. The timeout, the retries of the profile, and the latest end of the request are as they are without the second send.
- A SET is never sent again this way, because the unit may have carried it out. Only the retries of the profile repeat it.
- For SNMPv1 and SNMPv2c the library counts a reply whose PDU it cannot parse, but not one whose message around the PDU is damaged, such as a reply that is cut off. After a reply that is not counted, the request waits for its timeout.
- The read of `snmpEngineMaxMessageSize.0` at the open of a session is sent again in the same way, once for an open.
- The engine discovery at the open of a session waits for its timeout.

One cause is an SNMPv3 unit that writes another engine time in the message header than the one it encrypted with: AES takes the engine time as a part of its initialization vector, so the reply cannot be decrypted.

## The message size of a session

After a session opens, the library reads `snmpEngineMaxMessageSize.0` of the unit (SNMP-FRAMEWORK-MIB) with one GET, for every version, and waits for its reply with the timeout and the retries of the profile. A reply that cannot be parsed sends the GET again at once (see [A second send after a reply that cannot be parsed](#a-second-send-after-a-reply-that-cannot-be-parsed)). `NativeIdentity.unitMessageSize` holds the value, 0 when it was not read: no reply, an error status, an exception, or a value that is not a positive integer. The read never fails the open. `NativeIdentity.messageSize` holds the message size of the session, which an SNMPv3 request carries as `msgMaxSize`: the lower of the value read and the configured `maxMessageSize`, never below 484, and the configured size when the value was not read. The worker returns `unitMessageSize` with every completed result of the session, and the IOC process shows it per endpoint.

## Checks on a native response

- Error status and index stay separate from values.
- Response count, positional OID, and storage and type checks precede copying; a GETBULK reply is checked as the GETBULK bullet says.
- Repeated requested OIDs remain distinct positions.
- The transport rejects missing, extra, reordered, or inconsistent duplicate variable bindings (varbinds) in the reply to a GET or a SET.
- A GET batch of consecutive instances of one column of an SNMPv2c or SNMPv3 endpoint is sent as one GETBULK that names the instance before the first one and asks for one row per binding. Its reply is not checked by position: each row reaches the binding that has its OID, a row the unit left out is NoSuchInstance for its binding, a row that is not of the column or the end of the MIB view ends the rows and the bindings left are NoSuchInstance, a reply that stops short of the rows asked for with neither of these ends as ProtocolFailure with the error status 1 (tooBig) and the error index 0, and rows that repeat or whose last arc does not rise end as ResponseRejected. An error index is checked against the one variable of the request.
- Exceptions keep the NoSuchObject, NoSuchInstance, and EndOfMibView tags.
- Intermediate REPORT and RESEND observations are not successful data.

## Supported value types

| Value | Native transport contract |
| --- | --- |
| Integer | Integer32 range, even though the owned Value can store signed 64-bit |
| Unsigned32, Gauge32 | Same ASN wire tag; the expected binding supplies the owned tag |
| Counter32, TimeTicks | Distinct native tags, unsigned 32-bit range |
| Counter64 | Exact high and low 32-bit native fields, owned unsigned 64-bit value |
| Octets | Owned bytes including NUL, bounded by binding capacity |
| OID | 2 to 128 arcs, 32-bit native subidentifiers, and binding capacity |
| IPv4 | Exactly four native bytes |
| Opaque Float32, Float64 | Exact native storage width and retained floating bits |

## Limits of the representation

With the verified Net-SNMP build on Linux x86_64, `MAX_SUBID` is 4294967295. The native OID parser also limits `firstArc * 40 + secondArc` to that value. The transport rejects unsupported SET and binding OIDs before dispatch. The broader owned arc representation of Config does not bypass this native restriction.

The setting `checkRanges=false` cannot bypass wire or storage safety. The library reports native truncation as observed output and never reconstructs lost integer bits. EPICS device support applies additional [record conversion and storage rules](snmp-rewrite-contract.md#conversion-and-storage-rules).
