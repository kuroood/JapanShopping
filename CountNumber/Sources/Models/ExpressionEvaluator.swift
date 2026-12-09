import Foundation

/// 支持 + - * / 、小数与括号的简单表达式计算，例如 1550*2-500
enum ExpressionEvaluator {
    static func evaluate(_ text: String) -> Double? {
        var parser = Parser(text: text)
        guard let value = parser.parseExpression() else { return nil }
        parser.skipSpaces()
        guard parser.isAtEnd else { return nil }
        return value
    }

    private struct Parser {
        private let chars: [Character]
        private var index = 0

        init(text: String) {
            let normalized = text
                .replacingOccurrences(of: "×", with: "*")
                .replacingOccurrences(of: "÷", with: "/")
                .replacingOccurrences(of: "−", with: "-")
                .replacingOccurrences(of: " ", with: "")
            chars = Array(normalized)
        }

        var isAtEnd: Bool { index >= chars.count }

        mutating func skipSpaces() {
            while index < chars.count, chars[index] == " " {
                index += 1
            }
        }

        mutating func parseExpression() -> Double? {
            guard var value = parseTerm() else { return nil }
            while true {
                skipSpaces()
                guard index < chars.count, chars[index] == "+" || chars[index] == "-" else { break }
                let op = chars[index]
                index += 1
                guard let rhs = parseTerm() else { return nil }
                value = op == "+" ? value + rhs : value - rhs
            }
            return value
        }

        mutating func parseTerm() -> Double? {
            guard var value = parseFactor() else { return nil }
            while true {
                skipSpaces()
                guard index < chars.count, chars[index] == "*" || chars[index] == "/" else { break }
                let op = chars[index]
                index += 1
                guard let rhs = parseFactor() else { return nil }
                if op == "/" && rhs == 0 { return nil }
                value = op == "*" ? value * rhs : value / rhs
            }
            return value
        }

        mutating func parseFactor() -> Double? {
            skipSpaces()
            guard index < chars.count else { return nil }

            let current = chars[index]
            if current == "(" {
                index += 1
                guard let value = parseExpression() else { return nil }
                skipSpaces()
                guard index < chars.count, chars[index] == ")" else { return nil }
                index += 1
                return value
            }

            if current == "-" {
                index += 1
                guard let value = parseFactor() else { return nil }
                return -value
            }

            var digits = ""
            while index < chars.count, chars[index].isNumber || chars[index] == "." {
                digits.append(chars[index])
                index += 1
            }
            return Double(digits)
        }
    }
}
