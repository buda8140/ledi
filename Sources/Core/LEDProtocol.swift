import Foundation

/// Unified Protocol for BLEDDM / BLEDOM / Lotus Lantern Controllers
/// Uses ONLY verified 9-byte command formats
struct LEDProtocol {

    // MARK: - Lotus Lantern X "App Mode" Priming Packets
    // These packets unlock interactive BLE mode on many ELK-BLEDDM controllers
    static let primingPackets: [[UInt8]] = [
        [0x7E, 0x00, 0x03, 0x25, 0x00, 0x00, 0x00, 0x00, 0xEF], // mode init
        [0x7E, 0x00, 0x06, 0x01, 0x00, 0x00, 0x00, 0x00, 0xEF], // scene init
        [0x7E, 0x00, 0x05, 0x03, 0x00, 0x00, 0x00, 0x00, 0xEF]  // fake black color
    ]

    // MARK: - Enums

    enum CommandType: UInt8 {
        case power = 0x04
        case brightness = 0x01
        case speed = 0x02
        case selectEffect = 0x03
        case color = 0x05
        case mode = 0x06
    }
    
    enum Effect: UInt8 {
        case smoothRainbow = 0x25
        case sevenColorPulse = 0x26
        case redPulse = 0x27
        case greenPulse = 0x28
        case bluePulse = 0x29
        case yellowPulse = 0x2A
        case cyanPulse = 0x2B
        case purplePulse = 0x2C
        case whitePulse = 0x2D
        case redGreenFlow = 0x2E
        case redBlueFlow = 0x2F
        case greenBlueFlow = 0x30
        case sevenColorStrobe = 0x31
        case redStrobe = 0x32
        case greenStrobe = 0x33
        case blueStrobe = 0x34
        case yellowStrobe = 0x35
        case cyanStrobe = 0x36
        case purpleStrobe = 0x37
        case whiteStrobe = 0x38
        case fire = 0x3C
    }

    enum ProtocolVariant: Int, CaseIterable {
        case a = 0 // LinuxThings / Verified Primary (F0)
        case b = 1 // BLEDOM legacy (01 FF)
        case c = 2 // ELK specific (04 04)
        case d = 3 // Simple power variant
    }

    // MARK: - Power

    static func power(on: Bool, variant: ProtocolVariant) -> [UInt8] {
        switch variant {
        case .a:
            // ON: 7E 00 04 F0 00 01 FF 00 EF
            // OFF: 7E 00 04 00 00 00 FF 00 EF
            return on
                ? [0x7E, 0x00, 0x04, 0xF0, 0x00, 0x01, 0xFF, 0x00, 0xEF]
                : [0x7E, 0x00, 0x04, 0x00, 0x00, 0x00, 0xFF, 0x00, 0xEF]

        case .b:
            // ON: 7E 00 04 01 FF 00 00 00 EF
            return on
                ? [0x7E, 0x00, 0x04, 0x01, 0xFF, 0x00, 0x00, 0x00, 0xEF]
                : [0x7E, 0x00, 0x04, 0x00, 0x00, 0x00, 0xFF, 0x00, 0xEF]

        case .c:
            // ON: 7E 04 04 01 00 00 FF 00 EF
            return on
                ? [0x7E, 0x04, 0x04, 0x01, 0x00, 0x00, 0xFF, 0x00, 0xEF]
                : [0x7E, 0x00, 0x04, 0x00, 0x00, 0x00, 0xFF, 0x00, 0xEF]

        case .d:
            // ON: 7E 00 01 FF 00 00 00 00 EF
            // OFF: 7E 00 01 00 00 00 00 00 EF
            return on
                ? [0x7E, 0x00, 0x01, 0xFF, 0x00, 0x00, 0x00, 0x00, 0xEF]
                : [0x7E, 0x00, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0xEF]
        }
    }

    // MARK: - Color

    static func color(
        r: Int,
        g: Int,
        b: Int,
        variant: ProtocolVariant,
        isGRB: Bool = false
    ) -> [UInt8] {

        let rVal = UInt8(clamping: r)
        let gVal = UInt8(clamping: g)
        let bVal = UInt8(clamping: b)

        // Exact 9-byte packet: 7E 00 05 03 R G B 00 EF
        if isGRB {
            return [0x7E, 0x00, 0x05, 0x03, gVal, rVal, bVal, 0x00, 0xEF]
        } else {
            return [0x7E, 0x00, 0x05, 0x03, rVal, gVal, bVal, 0x00, 0xEF]
        }
    }

    // MARK: - Brightness

    static func brightness(_ value: Int, variant: ProtocolVariant) -> [UInt8] {
        let val = UInt8(clamping: value)

        switch variant {
        case .b:
            // 7E 00 01 ZZ FF 00 00 00 EF
            return [0x7E, 0x00, 0x01, val, 0xFF, 0x00, 0x00, 0x00, 0xEF]

        default:
            // 7E 00 01 ZZ 00 00 00 00 EF
            return [0x7E, 0x00, 0x01, val, 0x00, 0x00, 0x00, 0x00, 0xEF]
        }
    }

    // MARK: - Speed

    static func speed(_ value: Int) -> [UInt8] {
        let val = UInt8(clamping: value)
        // 7E 00 02 SS 00 00 00 00 EF
        return [0x7E, 0x00, 0x02, val, 0x00, 0x00, 0x00, 0x00, 0xEF]
    }

    // MARK: - Mode Activation

    static func enterMode(_ mm: UInt8) -> [UInt8] {
        // 7E 00 06 MM 00 00 00 00 EF
        return [0x7E, 0x00, 0x06, mm, 0x00, 0x00, 0x00, 0x00, 0xEF]
    }

    // MARK: - Effect Selection

    static func selectEffect(_ id: UInt8) -> [UInt8] {
        // 7E 00 03 ID 00 00 00 00 EF
        return [0x7E, 0x00, 0x03, id, 0x00, 0x00, 0x00, 0x00, 0xEF]
    }
}
