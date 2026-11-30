import Foundation

enum TempestParseError: Error, Equatable, Sendable {
    case missingField(String)
    case wrongType(String)
    case insufficientFields(expected: Int, actual: Int)
    case unsupportedMessageType(String)
}

enum JSONValue {
    static func double(at index: Int, in row: [JSONValue.Raw], field: String) throws -> Double {
        guard index < row.count else {
            throw TempestParseError.insufficientFields(expected: index + 1, actual: row.count)
        }
        guard let value = row[index].asDouble else {
            throw TempestParseError.wrongType(field)
        }
        return value
    }

    static func int(at index: Int, in row: [JSONValue.Raw], field: String) throws -> Int {
        let value = try double(at: index, in: row, field: field)
        return Int(value)
    }

    static func optionalDouble(at index: Int, in row: [JSONValue.Raw]) -> Double? {
        guard index < row.count else { return nil }
        return row[index].asDouble
    }

    static func observationRow(from obs: [Any]) throws -> [Raw] {
        guard let first = obs.first as? [Any] else {
            throw TempestParseError.missingField("obs")
        }
        return first.map { Raw($0) }
    }

    struct Raw {
        private let storage: JSONScalar?

        init(_ value: Any?) {
            switch value {
            case let number as Double:
                storage = .number(number)
            case let number as Int:
                storage = .number(Double(number))
            case let number as NSNumber:
                storage = .number(number.doubleValue)
            case is NSNull:
                storage = .null
            default:
                storage = nil
            }
        }

        var asDouble: Double? {
            switch storage {
            case let .number(value):
                return value
            case .null, nil:
                return nil
            }
        }
    }

    private enum JSONScalar: Sendable {
        case number(Double)
        case null
    }
}