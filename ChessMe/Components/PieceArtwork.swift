import SwiftUI

// Staunton outlines are Colin M.L. Burnett's chess pieces, used under the
// 3-clause BSD license. Royal Court recolors those outlines. Adventure,
// Heroes, and World Stage are original drawings.
//
// Copyright (c) Colin M.L. Burnett
// Redistribution and use in source and binary forms, with or without
// modification, are permitted provided that the following conditions are met:
// 1. Redistributions of source code must retain the above copyright notice,
//    this list of conditions and the following disclaimer.
// 2. Redistributions in binary form must reproduce the above copyright notice,
//    this list of conditions and the following disclaimer in the documentation
//    and/or other materials provided with the distribution.
// 3. Neither the name of the author nor the names of its contributors may be
//    used to endorse or promote products derived from this software without
//    specific prior written permission.
// THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
// AND ANY EXPRESS OR IMPLIED WARRANTIES ARE DISCLAIMED.

enum PieceTone {
    case body
    case line
    case gleam
}

struct PieceMark {
    var path: Path
    var fill: PieceTone?
    var stroke: PieceTone?
    var lineWidth: CGFloat
    var cap: CGLineCap
    var join: CGLineJoin
    var evenOdd: Bool
}

struct PiecePalette {
    var highlight: Color
    var body: Color
    var shade: Color
    var line: Color
    var gleam: Color

    func color(for tone: PieceTone) -> Color {
        switch tone {
        case .body: return body
        case .line: return line
        case .gleam: return gleam
        }
    }

    static func make(theme: PieceTheme, color: ChessPieceColor) -> PiecePalette {
        switch (theme, color) {
        case (.classic, .white):
            return PiecePalette(
                highlight: Color(red: 1, green: 1, blue: 0.99),
                body: Color(red: 0.96, green: 0.95, blue: 0.93),
                shade: Color(red: 0.86, green: 0.84, blue: 0.80),
                line: Color(red: 0.12, green: 0.12, blue: 0.13),
                gleam: .white
            )
        case (.classic, .black):
            return PiecePalette(
                highlight: Color(red: 0.28, green: 0.28, blue: 0.30),
                body: Color(red: 0.12, green: 0.12, blue: 0.13),
                shade: Color(red: 0.04, green: 0.04, blue: 0.05),
                line: Color(red: 0.05, green: 0.05, blue: 0.06),
                gleam: Color(red: 0.94, green: 0.94, blue: 0.92)
            )
        case (.royal, .white):
            return PiecePalette(
                highlight: Color(red: 1, green: 0.98, blue: 0.90),
                body: Color(red: 0.96, green: 0.89, blue: 0.70),
                shade: Color(red: 0.78, green: 0.62, blue: 0.32),
                line: Color(red: 0.55, green: 0.38, blue: 0.10),
                gleam: Color(red: 1, green: 0.95, blue: 0.78)
            )
        case (.royal, .black):
            return PiecePalette(
                highlight: Color(red: 0.62, green: 0.22, blue: 0.28),
                body: Color(red: 0.42, green: 0.10, blue: 0.16),
                shade: Color(red: 0.20, green: 0.04, blue: 0.07),
                line: Color(red: 0.78, green: 0.62, blue: 0.28),
                gleam: Color(red: 0.96, green: 0.88, blue: 0.66)
            )
        case (.adventure, .white):
            return PiecePalette(
                highlight: Color(red: 0.96, green: 0.84, blue: 0.62),
                body: Color(red: 0.82, green: 0.58, blue: 0.30),
                shade: Color(red: 0.52, green: 0.32, blue: 0.14),
                line: Color(red: 0.28, green: 0.15, blue: 0.06),
                gleam: Color(red: 0.98, green: 0.90, blue: 0.74)
            )
        case (.adventure, .black):
            return PiecePalette(
                highlight: Color(red: 0.48, green: 0.32, blue: 0.18),
                body: Color(red: 0.26, green: 0.15, blue: 0.08),
                shade: Color(red: 0.10, green: 0.06, blue: 0.03),
                line: Color(red: 0.08, green: 0.04, blue: 0.02),
                gleam: Color(red: 0.86, green: 0.70, blue: 0.46)
            )
        case (.heroes, .white):
            return PiecePalette(
                highlight: Color(red: 0.96, green: 0.97, blue: 1),
                body: Color(red: 0.74, green: 0.79, blue: 0.88),
                shade: Color(red: 0.42, green: 0.48, blue: 0.60),
                line: Color(red: 0.14, green: 0.17, blue: 0.26),
                gleam: .white
            )
        case (.heroes, .black):
            return PiecePalette(
                highlight: Color(red: 0.28, green: 0.34, blue: 0.52),
                body: Color(red: 0.10, green: 0.12, blue: 0.22),
                shade: Color(red: 0.03, green: 0.04, blue: 0.08),
                line: Color(red: 0.74, green: 0.62, blue: 0.32),
                gleam: Color(red: 0.78, green: 0.84, blue: 0.96)
            )
        case (.world, .white):
            return PiecePalette(
                highlight: Color(red: 1, green: 0.99, blue: 0.97),
                body: Color(red: 0.93, green: 0.91, blue: 0.87),
                shade: Color(red: 0.72, green: 0.68, blue: 0.62),
                line: Color(red: 0.38, green: 0.35, blue: 0.32),
                gleam: .white
            )
        case (.world, .black):
            return PiecePalette(
                highlight: Color(red: 0.38, green: 0.36, blue: 0.34),
                body: Color(red: 0.16, green: 0.15, blue: 0.14),
                shade: Color(red: 0.05, green: 0.05, blue: 0.05),
                line: Color(red: 0.62, green: 0.58, blue: 0.54),
                gleam: Color(red: 0.90, green: 0.88, blue: 0.84)
            )
        }
    }
}

enum PieceArtwork {
    private struct Key: Hashable {
        var theme: PieceTheme
        var type: ChessPieceType
        var color: ChessPieceColor
    }

    private static let stored: [Key: [PieceMark]] = {
        var result: [Key: [PieceMark]] = [:]
        for theme in PieceTheme.allCases {
            for type in ChessPieceType.allCases {
                for color in ChessPieceColor.allCases {
                    let key = Key(theme: theme, type: type, color: color)
                    result[key] = drawn(theme: theme, type: type, color: color)
                }
            }
        }
        return result
    }()

    static func marks(theme: PieceTheme, type: ChessPieceType, color: ChessPieceColor) -> [PieceMark] {
        stored[Key(theme: theme, type: type, color: color)] ?? []
    }

    private static func drawn(theme: PieceTheme, type: ChessPieceType, color: ChessPieceColor) -> [PieceMark] {
        switch theme {
        case .classic, .royal:
            return StauntonMarkup.marks(type: type, color: color)
        case .adventure:
            return StauntonMarkup.marks(type: type, color: color).map { mark in
                var carved = mark
                carved.path = squat(mark.path)
                carved.lineWidth *= 1.45
                return carved
            }
        case .heroes:
            return CutPieces.marks(type)
        case .world:
            return CeramicPieces.marks(type)
        }
    }

    /// Wider and shorter, with the foot line held still.
    private static func squat(_ path: Path) -> Path {
        let toOrigin = CGAffineTransform(translationX: -22.5, y: -39)
        let scale = CGAffineTransform(scaleX: 1.22, y: 0.78)
        let back = CGAffineTransform(translationX: 22.5, y: 39)
        return path.applying(toOrigin.concatenating(scale).concatenating(back))
    }
}

private enum StauntonMarkup {
    static func marks(type: ChessPieceType, color: ChessPieceColor) -> [PieceMark] {
        let light = color == .white
        return SVGPieceReader.marks(in: StauntonDrawings.source(type: type, color: color), lightPiece: light)
    }
}

private enum SVGColor {
    case none
    case black
    case white

    init(raw: String) {
        switch raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "none": self = .none
        case "white", "#fff", "#ffffff": self = .white
        default: self = .black
        }
    }
}

private struct SVGPaint {
    var fill: SVGColor = .black
    var stroke: SVGColor = .none
    var strokeWidth: CGFloat = 1
    var cap: CGLineCap = .butt
    var join: CGLineJoin = .miter
    var evenOdd = false
    var transform = CGAffineTransform.identity

    mutating func apply(_ attributes: [String: String]) {
        if let value = attributes["fill"] { fill = SVGColor(raw: value) }
        if let value = attributes["stroke"] { stroke = SVGColor(raw: value) }
        if let value = attributes["stroke-width"], let width = Double(value) { strokeWidth = CGFloat(width) }
        if let value = attributes["stroke-linecap"] { cap = Self.lineCap(value) }
        if let value = attributes["stroke-linejoin"] { join = Self.lineJoin(value) }
        if let value = attributes["fill-rule"] { evenOdd = value.lowercased().contains("evenodd") }
        if let value = attributes["style"] { apply(style: value) }
        if let value = attributes["transform"] {
            transform = Self.transformList(value).concatenating(transform)
        }
    }

    mutating func apply(style: String) {
        for part in style.split(separator: ";") {
            let bits = part.split(separator: ":", maxSplits: 1)
            guard bits.count == 2 else { continue }
            let key = bits[0].trimmingCharacters(in: .whitespaces).lowercased()
            let value = bits[1].trimmingCharacters(in: .whitespaces)
            switch key {
            case "fill": fill = SVGColor(raw: value)
            case "stroke": stroke = SVGColor(raw: value)
            case "stroke-width":
                if let width = Double(value) { strokeWidth = CGFloat(width) }
            case "stroke-linecap": cap = Self.lineCap(value)
            case "stroke-linejoin": join = Self.lineJoin(value)
            case "fill-rule": evenOdd = value.lowercased().contains("evenodd")
            default: break
            }
        }
    }

    func tone(_ color: SVGColor, fill: Bool, lightPiece: Bool) -> PieceTone? {
        switch (color, lightPiece, fill) {
        case (.none, _, _): return nil
        case (.white, true, _): return .body
        case (.black, true, _): return .line
        case (.white, false, _): return .gleam
        case (.black, false, true): return .body
        case (.black, false, false): return .line
        }
    }

    static func lineCap(_ raw: String) -> CGLineCap {
        switch raw.lowercased() {
        case "round": return .round
        case "square": return .square
        default: return .butt
        }
    }

    static func lineJoin(_ raw: String) -> CGLineJoin {
        switch raw.lowercased() {
        case "round": return .round
        case "bevel": return .bevel
        default: return .miter
        }
    }

    static func transformList(_ source: String) -> CGAffineTransform {
        var parts: [CGAffineTransform] = []
        var index = source.startIndex
        while index < source.endIndex {
            while index < source.endIndex, !source[index].isLetter {
                index = source.index(after: index)
            }
            guard index < source.endIndex else { break }
            let nameStart = index
            while index < source.endIndex, source[index].isLetter {
                index = source.index(after: index)
            }
            let name = String(source[nameStart..<index])
            guard let open = source[index...].firstIndex(of: "("),
                  let close = source[open...].firstIndex(of: ")") else { break }
            let numbers = SVGPath.numbers(in: String(source[source.index(after: open)..<close]))
            index = source.index(after: close)
            switch name {
            case "translate":
                parts.append(CGAffineTransform(translationX: numbers.first ?? 0, y: numbers.count > 1 ? numbers[1] : 0))
            case "scale":
                let sx = numbers.first ?? 1
                parts.append(CGAffineTransform(scaleX: sx, y: numbers.count > 1 ? numbers[1] : sx))
            case "matrix" where numbers.count >= 6:
                parts.append(CGAffineTransform(a: numbers[0], b: numbers[1], c: numbers[2], d: numbers[3], tx: numbers[4], ty: numbers[5]))
            default:
                break
            }
        }
        return parts.reduce(.identity) { result, part in
            part.concatenating(result)
        }
    }
}

private enum SVGPieceReader {
    static func marks(in source: String, lightPiece: Bool) -> [PieceMark] {
        var marks: [PieceMark] = []
        var stack = [SVGPaint()]
        var index = source.startIndex
        while let open = source[index...].firstIndex(of: "<") {
            let after = source.index(after: open)
            guard after < source.endIndex, let close = source[after...].firstIndex(of: ">") else { break }
            let head = source[after]
            if head == "/" {
                if stack.count > 1 { stack.removeLast() }
            } else if head != "!" && head != "?" {
                let raw = String(source[after..<close])
                let selfClosing = raw.hasSuffix("/")
                let body = selfClosing ? String(raw.dropLast()) : raw
                let (name, attributes) = tag(body)
                switch name {
                case "g":
                    var paint = stack.last ?? SVGPaint()
                    paint.apply(attributes)
                    stack.append(paint)
                    if selfClosing, stack.count > 1 { stack.removeLast() }
                case "path":
                    var paint = stack.last ?? SVGPaint()
                    paint.apply(attributes)
                    if let data = attributes["d"] {
                        marks.append(mark(path: SVGPath.build(data).applying(paint.transform), paint: paint, lightPiece: lightPiece))
                    }
                case "circle":
                    var paint = stack.last ?? SVGPaint()
                    paint.apply(attributes)
                    let cx = Double(attributes["cx"] ?? "") ?? 0
                    let cy = Double(attributes["cy"] ?? "") ?? 0
                    let radius = Double(attributes["r"] ?? "") ?? 0
                    var path = Path()
                    path.addEllipse(in: CGRect(x: cx - radius, y: cy - radius, width: radius * 2, height: radius * 2))
                    marks.append(mark(path: path.applying(paint.transform), paint: paint, lightPiece: lightPiece))
                default:
                    break
                }
            }
            index = source.index(after: close)
        }
        return marks
    }

    private static func mark(path: Path, paint: SVGPaint, lightPiece: Bool) -> PieceMark {
        PieceMark(
            path: path,
            fill: paint.tone(paint.fill, fill: true, lightPiece: lightPiece),
            stroke: paint.tone(paint.stroke, fill: false, lightPiece: lightPiece),
            lineWidth: paint.strokeWidth,
            cap: paint.cap,
            join: paint.join,
            evenOdd: paint.evenOdd
        )
    }

    private static func tag(_ body: String) -> (String, [String: String]) {
        var index = body.startIndex
        func skipSpace() {
            while index < body.endIndex, body[index].isWhitespace || body[index] == "/" {
                index = body.index(after: index)
            }
        }
        skipSpace()
        let nameStart = index
        while index < body.endIndex, body[index].isLetter || body[index] == ":" {
            index = body.index(after: index)
        }
        let name = String(body[nameStart..<index])
        var attributes: [String: String] = [:]
        while index < body.endIndex {
            skipSpace()
            let keyStart = index
            while index < body.endIndex, body[index] != "=" && !body[index].isWhitespace && body[index] != "/" {
                index = body.index(after: index)
            }
            let key = String(body[keyStart..<index])
            guard !key.isEmpty else { break }
            while index < body.endIndex, body[index] != "=" { index = body.index(after: index) }
            guard index < body.endIndex else { break }
            index = body.index(after: index)
            skipSpace()
            guard index < body.endIndex else { break }
            let quote = body[index]
            guard quote == "\"" || quote == "'" else { break }
            index = body.index(after: index)
            let valueStart = index
            while index < body.endIndex, body[index] != quote { index = body.index(after: index) }
            attributes[key] = String(body[valueStart..<index])
            if index < body.endIndex { index = body.index(after: index) }
        }
        return (name, attributes)
    }
}

private enum SVGPath {
    static func numbers(in source: String) -> [CGFloat] {
        tokenize(source).compactMap { token in
            if case let .number(value) = token { return value }
            return nil
        }
    }

    static func build(_ data: String) -> Path {
        let tokens = tokenize(data)
        var path = Path()
        var current = CGPoint.zero
        var subpathStart = CGPoint.zero
        var lastCubic: CGPoint?
        var index = 0
        var command: Character = "M"

        func number() -> CGFloat? {
            guard index < tokens.count, case let .number(value) = tokens[index] else { return nil }
            index += 1
            return value
        }

        while index < tokens.count {
            if case let .command(letter) = tokens[index] {
                command = letter
                index += 1
            }
            if command == "Z" || command == "z" {
                path.closeSubpath()
                current = subpathStart
                lastCubic = nil
                continue
            }
            let relative = command.isLowercase
            switch command.lowercased() {
            case "m":
                guard let x = number(), let y = number() else { return path }
                let point = relative ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
                path.move(to: point)
                current = point
                subpathStart = point
                lastCubic = nil
                command = relative ? "l" : "L"
            case "l":
                guard let x = number(), let y = number() else { return path }
                let point = relative ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
                path.addLine(to: point)
                current = point
                lastCubic = nil
            case "h":
                guard let x = number() else { return path }
                let point = CGPoint(x: relative ? current.x + x : x, y: current.y)
                path.addLine(to: point)
                current = point
                lastCubic = nil
            case "v":
                guard let y = number() else { return path }
                let point = CGPoint(x: current.x, y: relative ? current.y + y : y)
                path.addLine(to: point)
                current = point
                lastCubic = nil
            case "c":
                guard let x1 = number(), let y1 = number(), let x2 = number(), let y2 = number(), let x = number(), let y = number() else { return path }
                let control1 = relative ? CGPoint(x: current.x + x1, y: current.y + y1) : CGPoint(x: x1, y: y1)
                let control2 = relative ? CGPoint(x: current.x + x2, y: current.y + y2) : CGPoint(x: x2, y: y2)
                let point = relative ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
                path.addCurve(to: point, control1: control1, control2: control2)
                lastCubic = control2
                current = point
            case "s":
                guard let x2 = number(), let y2 = number(), let x = number(), let y = number() else { return path }
                let control1 = lastCubic.map { CGPoint(x: 2 * current.x - $0.x, y: 2 * current.y - $0.y) } ?? current
                let control2 = relative ? CGPoint(x: current.x + x2, y: current.y + y2) : CGPoint(x: x2, y: y2)
                let point = relative ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
                path.addCurve(to: point, control1: control1, control2: control2)
                lastCubic = control2
                current = point
            case "a":
                guard let rx = number(), let ry = number(), let angle = number(), let large = number(), let sweep = number(), let x = number(), let y = number() else { return path }
                let point = relative ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
                addArc(&path, from: current, rx: rx, ry: ry, angle: angle, large: large != 0, sweep: sweep != 0, to: point)
                current = point
                lastCubic = nil
            default:
                return path
            }
        }
        return path
    }

    private enum Token {
        case command(Character)
        case number(CGFloat)
    }

    private static func tokenize(_ data: String) -> [Token] {
        var tokens: [Token] = []
        var index = data.startIndex
        while index < data.endIndex {
            let character = data[index]
            if character.isLetter {
                tokens.append(.command(character))
                index = data.index(after: index)
                continue
            }
            if character == "," || character.isWhitespace {
                index = data.index(after: index)
                continue
            }
            let start = index
            if character == "+" || character == "-" { index = data.index(after: index) }
            var dotted = false
            var exponent = false
            while index < data.endIndex {
                let next = data[index]
                if next.isNumber {
                    index = data.index(after: index)
                    continue
                }
                if next == ".", !dotted, !exponent {
                    dotted = true
                    index = data.index(after: index)
                    continue
                }
                if (next == "e" || next == "E"), !exponent {
                    exponent = true
                    index = data.index(after: index)
                    if index < data.endIndex, data[index] == "+" || data[index] == "-" {
                        index = data.index(after: index)
                    }
                    continue
                }
                break
            }
            if let value = Double(data[start..<index]), index > start {
                tokens.append(.number(CGFloat(value)))
            } else {
                index = data.index(after: start)
            }
        }
        return tokens
    }

    private static func addArc(
        _ path: inout Path,
        from start: CGPoint,
        rx: CGFloat,
        ry: CGFloat,
        angle: CGFloat,
        large: Bool,
        sweep: Bool,
        to end: CGPoint
    ) {
        if rx == 0 || ry == 0 || start == end {
            path.addLine(to: end)
            return
        }
        var radiusX = abs(rx)
        var radiusY = abs(ry)
        let phi = angle * .pi / 180
        let cosPhi = cos(phi)
        let sinPhi = sin(phi)
        let dx = (start.x - end.x) / 2
        let dy = (start.y - end.y) / 2
        let x1 = cosPhi * dx + sinPhi * dy
        let y1 = -sinPhi * dx + cosPhi * dy
        var rx2 = radiusX * radiusX
        var ry2 = radiusY * radiusY
        let lambda = (x1 * x1) / rx2 + (y1 * y1) / ry2
        if lambda > 1 {
            let grow = sqrt(lambda)
            radiusX *= grow
            radiusY *= grow
            rx2 = radiusX * radiusX
            ry2 = radiusY * radiusY
        }
        let numerator = max(0, rx2 * ry2 - rx2 * y1 * y1 - ry2 * x1 * x1)
        let denominator = rx2 * y1 * y1 + ry2 * x1 * x1
        let root = denominator == 0 ? 0 : sqrt(numerator / denominator)
        let sign: CGFloat = large == sweep ? -1 : 1
        let centerX = sign * root * (radiusX * y1 / radiusY)
        let centerY = sign * root * -(radiusY * x1 / radiusX)
        let cx = cosPhi * centerX - sinPhi * centerY + (start.x + end.x) / 2
        let cy = sinPhi * centerX + cosPhi * centerY + (start.y + end.y) / 2

        func vectorAngle(_ ux: CGFloat, _ uy: CGFloat, _ vx: CGFloat, _ vy: CGFloat) -> CGFloat {
            let length = sqrt(ux * ux + uy * uy) * sqrt(vx * vx + vy * vy)
            guard length > 0 else { return 0 }
            let dot = max(-1, min(1, (ux * vx + uy * vy) / length))
            let unsigned = acos(dot)
            return ux * vy - uy * vx < 0 ? -unsigned : unsigned
        }

        let theta = vectorAngle(1, 0, (x1 - centerX) / radiusX, (y1 - centerY) / radiusY)
        var delta = vectorAngle(
            (x1 - centerX) / radiusX,
            (y1 - centerY) / radiusY,
            (-x1 - centerX) / radiusX,
            (-y1 - centerY) / radiusY
        )
        if !sweep, delta > 0 { delta -= 2 * .pi }
        if sweep, delta < 0 { delta += 2 * .pi }
        let segments = max(1, Int(ceil(abs(delta) / (.pi / 2))))
        let step = delta / CGFloat(segments)
        for segment in 0..<segments {
            let t1 = theta + step * CGFloat(segment)
            let t2 = t1 + step
            let alpha = sin(step) * (sqrt(4 + 3 * pow(tan(step / 2), 2)) - 1) / 3
            func point(_ t: CGFloat) -> CGPoint {
                let x = radiusX * cos(t)
                let y = radiusY * sin(t)
                return CGPoint(x: cosPhi * x - sinPhi * y + cx, y: sinPhi * x + cosPhi * y + cy)
            }
            func derivative(_ t: CGFloat) -> CGPoint {
                let x = -radiusX * sin(t)
                let y = radiusY * cos(t)
                return CGPoint(x: cosPhi * x - sinPhi * y, y: sinPhi * x + cosPhi * y)
            }
            let p1 = point(t1)
            let p2 = point(t2)
            let d1 = derivative(t1)
            let d2 = derivative(t2)
            path.addCurve(
                to: p2,
                control1: CGPoint(x: p1.x + alpha * d1.x, y: p1.y + alpha * d1.y),
                control2: CGPoint(x: p2.x - alpha * d2.x, y: p2.y - alpha * d2.y)
            )
        }
    }
}

/// Angular armor. Straight cuts, one family of proportions.
private enum CutPieces {
    static func marks(_ type: ChessPieceType) -> [PieceMark] {
        switch type {
        case .king: return king
        case .queen: return queen
        case .rook: return rook
        case .bishop: return bishop
        case .knight: return knight
        case .pawn: return pawn
        }
    }

    private static var king: [PieceMark] {
        StauntonMarkup.marks(type: .king, color: .white)
    }

    private static var queen: [PieceMark] {
        [
            filled("M8 17.5L11.2 8.2L15.2 17.5L18.6 6.4L22.5 17.5L26.4 6.4L29.8 17.5L33.8 8.2L37 17.5L34.2 33H10.8Z"),
            filled("M8.2 33H36.8V40.2H8.2Z"),
            stroked("M12 33H33"),
        ]
    }

    private static var rook: [PieceMark] {
        [
            filled("M11 40.2H34V35.2H32.2V30.6H31V17.6H34V8.6H29.4V13.2H25.2V8.6H19.8V13.2H15.6V8.6H11V17.6H14V30.6H12.8V35.2H11Z"),
            stroked("M14 17.6H31 M12.8 30.6H32.2"),
        ]
    }

    private static var bishop: [PieceMark] {
        [
            filled("M22.5 3.4L31.2 16.2L33.4 33H11.6L13.8 16.2Z"),
            filled("M10 33H35V40.2H10Z"),
            stroked("M22.5 14.5V24"),
        ]
    }

    private static var knight: [PieceMark] {
        StauntonMarkup.marks(type: .knight, color: .white)
    }

    private static var pawn: [PieceMark] {
        [
            filled("M22.5 6.2C26.8 6.2 29.4 9.2 29.4 13.2C29.4 16 28.2 18.2 26.2 19.4C30.2 22.2 32.6 28 33.4 33.2H11.6C12.4 28 14.8 22.2 18.8 19.4C16.8 18.2 15.6 16 15.6 13.2C15.6 9.2 18.2 6.2 22.5 6.2Z"),
            filled("M10.4 33.2H34.6V40.2H10.4Z"),
        ]
    }

    private static func filled(_ data: String) -> PieceMark {
        PieceMark(path: SVGPath.build(data), fill: .body, stroke: .line, lineWidth: 1.35, cap: .butt, join: .miter, evenOdd: false)
    }

    private static func stroked(_ data: String) -> PieceMark {
        PieceMark(path: SVGPath.build(data), fill: nil, stroke: .line, lineWidth: 1.15, cap: .butt, join: .miter, evenOdd: false)
    }
}

/// Tall ceramic. Narrow feet, continuous outlines, a separate head on the knight.
private enum CeramicPieces {
    static func marks(_ type: ChessPieceType) -> [PieceMark] {
        switch type {
        case .king: return king
        case .queen: return queen
        case .rook: return rook
        case .bishop: return bishop
        case .knight: return knight
        case .pawn: return pawn
        }
    }

    private static var king: [PieceMark] {
        [
            filled("M20.4 1.8H24.6V5.6H29.6V9.2H24.6V12.4C29.8 15.2 32.4 26 31.2 35L33 41.2H12L13.8 35C12.6 26 15.2 15.2 20.4 12.4V9.2H15.4V5.6H20.4Z"),
        ]
    }

    private static var queen: [PieceMark] {
        StauntonMarkup.marks(type: .queen, color: .white).map { mark in
            var taller = mark
            taller.path = mark.path.applying(tall)
            return taller
        }
    }

    private static var rook: [PieceMark] {
        [
            filled("M13.2 41.2H31.8V31.5H34.2V15.2H29.4V6.2H23.8V12.4H21.2V6.2H15.6V15.2H10.8V31.5H13.2Z"),
        ]
    }

    private static var bishop: [PieceMark] {
        [
            filled("M22.5 3.2C24.2 8 28.6 14 30.2 22C32 30 32.4 35 31.6 41.2H13.4C12.6 35 13 30 14.8 22C16.4 14 20.8 8 22.5 3.2Z"),
            stroked("M22.5 16.5V25.5"),
        ]
    }

    private static var knight: [PieceMark] {
        StauntonMarkup.marks(type: .knight, color: .white).map { mark in
            var taller = mark
            taller.path = mark.path.applying(tall)
            return taller
        }
    }

    /// Stretch the horse upward from the foot so the ceramic knight is taller than Staunton.
    private static let tall = CGAffineTransform(translationX: 0, y: -40)
        .concatenating(CGAffineTransform(scaleX: 0.94, y: 1.08))
        .concatenating(CGAffineTransform(translationX: 1.8, y: 40))

    private static var pawn: [PieceMark] {
        [
            filled("M22.5 4.6C26.4 4.6 28.8 7.4 28.8 11.2C28.8 14.2 27.2 16.4 25.2 17.4C28.6 20.2 30.6 27 31.2 35.2L32.4 41.2H12.6L13.8 35.2C14.4 27 16.4 20.2 19.8 17.4C17.8 16.4 16.2 14.2 16.2 11.2C16.2 7.4 18.6 4.6 22.5 4.6Z"),
        ]
    }

    private static func filled(_ data: String) -> PieceMark {
        PieceMark(path: SVGPath.build(data), fill: .body, stroke: .line, lineWidth: 1.25, cap: .round, join: .round, evenOdd: false)
    }

    private static func stroked(_ data: String) -> PieceMark {
        PieceMark(path: SVGPath.build(data), fill: nil, stroke: .line, lineWidth: 1.35, cap: .round, join: .round, evenOdd: false)
    }
}
