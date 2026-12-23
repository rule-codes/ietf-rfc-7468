#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_7468
    import Testing

    extension Allocations {
        static let labelText = "CERTIFICATE"
        static let messageText = "-----BEGIN CERTIFICATE-----\nAQID\n-----END CERTIFICATE-----\n"

        @Test
        func `IETF.RFC.7468.Label.init(_: some StringProtocol) makes at most 1 allocation`() {
            Self.record("IETF.RFC.`7468`.Label.init(_: some StringProtocol)", expected: 1) {
                do throws(IETF.RFC.`7468`.Error) {
                    Benchmark.consume(try IETF.RFC.`7468`.Label(Self.labelText))
                } catch {
                    Issue.record(error)
                }
            }
        }

        // CEILING: A valid message makes six: the label, the message array, the filtered base64 text, the decoded bytes,
        //   their copy as `[UInt8]`, and the contents. `Message.contents` is `[UInt8]` where the decoder gives `[Byte]`.
        @Test
        func `IETF.RFC.7468.Message.init(ascii: some StringProtocol, strictness: IETF.RFC.7468.Strictness) makes at most 6 allocations`() {
            Self.record("IETF.RFC.`7468`.Message.init(ascii: some StringProtocol, strictness: IETF.RFC.`7468`.Strictness)", expected: 6) {
                do throws(IETF.RFC.`7468`.Error) {
                    Benchmark.consume(try IETF.RFC.`7468`.Message(ascii: Self.messageText))
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `Array.init(ascii: some StringProtocol, strictness: IETF.RFC.7468.Strictness) makes at most 6 allocations`() {
            Self.record("Array.init(ascii: some StringProtocol, strictness: IETF.RFC.`7468`.Strictness)", expected: 6) {
                do throws(IETF.RFC.`7468`.Error) {
                    Benchmark.consume(try [IETF.RFC.`7468`.Message](ascii: Self.messageText))
                } catch {
                    Issue.record(error)
                }
            }
        }
    }
#endif
