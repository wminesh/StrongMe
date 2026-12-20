//
//  AnatomicalVectorData.swift
//  StrongMe
//
//  Production Anatomical Vector Engine & Datasets (MuscleWiki Architecture)
//  Vector coordinates licensed under the MIT License (Copyright © 2026 Melih Colpan).
//

import SwiftUI

// MARK: - SVG Path Parser & Command Representation

enum SVGPathCommand {
    case moveTo(x: CGFloat, y: CGFloat, relative: Bool)
    case lineTo(x: CGFloat, y: CGFloat, relative: Bool)
    case horizontalLineTo(x: CGFloat, relative: Bool)
    case verticalLineTo(y: CGFloat, relative: Bool)
    case curveTo(x1: CGFloat, y1: CGFloat, x2: CGFloat, y2: CGFloat, x: CGFloat, y: CGFloat, relative: Bool)
    case smoothCurveTo(x2: CGFloat, y2: CGFloat, x: CGFloat, y: CGFloat, relative: Bool)
    case quadraticCurveTo(x1: CGFloat, y1: CGFloat, x: CGFloat, y: CGFloat, relative: Bool)
    case smoothQuadraticCurveTo(x: CGFloat, y: CGFloat, relative: Bool)
    case arcTo(rx: CGFloat, ry: CGFloat, angle: CGFloat, largeArc: Bool, sweep: Bool, x: CGFloat, y: CGFloat, relative: Bool)
    case closePath
}

struct SVGPathParser {
    static func parse(_ pathString: String) -> [SVGPathCommand] {
        var commands: [SVGPathCommand] = []
        var index = pathString.startIndex
        var currentCommand: Character = "M"

        func skipWhitespaceAndCommas() {
            while index < pathString.endIndex {
                let char = pathString[index]
                if char == " " || char == "," || char == "\n" || char == "\t" || char == "\r" {
                    index = pathString.index(after: index)
                } else {
                    break
                }
            }
        }

        func parseNumber() -> CGFloat? {
            skipWhitespaceAndCommas()
            guard index < pathString.endIndex else { return nil }

            var numStr = ""
            var hasDecimal = false
            var hasExponent = false

            if pathString[index] == "-" || pathString[index] == "+" {
                numStr.append(pathString[index])
                index = pathString.index(after: index)
            }

            while index < pathString.endIndex {
                let char = pathString[index]

                if char.isNumber {
                    numStr.append(char)
                    index = pathString.index(after: index)
                } else if char == "." && !hasDecimal && !hasExponent {
                    hasDecimal = true
                    numStr.append(char)
                    index = pathString.index(after: index)
                } else if (char == "e" || char == "E") && !hasExponent {
                    hasExponent = true
                    numStr.append(char)
                    index = pathString.index(after: index)
                    if index < pathString.endIndex && (pathString[index] == "-" || pathString[index] == "+") {
                        numStr.append(pathString[index])
                        index = pathString.index(after: index)
                    }
                } else {
                    break
                }
            }

            return Double(numStr).map { CGFloat($0) }
        }

        func parseFlag() -> Bool? {
            skipWhitespaceAndCommas()
            guard index < pathString.endIndex else { return nil }
            let char = pathString[index]
            if char == "0" || char == "1" {
                index = pathString.index(after: index)
                return char == "1"
            }
            return nil
        }

        while index < pathString.endIndex {
            skipWhitespaceAndCommas()
            guard index < pathString.endIndex else { break }

            let char = pathString[index]

            if char.isLetter && char != "e" && char != "E" {
                currentCommand = char
                index = pathString.index(after: index)
            }

            let isRelative = currentCommand.isLowercase
            let cmd = currentCommand.uppercased().first!

            switch cmd {
            case "M":
                if let x = parseNumber(), let y = parseNumber() {
                    commands.append(.moveTo(x: x, y: y, relative: isRelative))
                    currentCommand = isRelative ? "l" : "L"
                }

            case "L":
                if let x = parseNumber(), let y = parseNumber() {
                    commands.append(.lineTo(x: x, y: y, relative: isRelative))
                }

            case "H":
                if let x = parseNumber() {
                    commands.append(.horizontalLineTo(x: x, relative: isRelative))
                }

            case "V":
                if let y = parseNumber() {
                    commands.append(.verticalLineTo(y: y, relative: isRelative))
                }

            case "C":
                if let x1 = parseNumber(), let y1 = parseNumber(),
                   let x2 = parseNumber(), let y2 = parseNumber(),
                   let x = parseNumber(), let y = parseNumber() {
                    commands.append(.curveTo(x1: x1, y1: y1, x2: x2, y2: y2, x: x, y: y, relative: isRelative))
                }

            case "S":
                if let x2 = parseNumber(), let y2 = parseNumber(),
                   let x = parseNumber(), let y = parseNumber() {
                    commands.append(.smoothCurveTo(x2: x2, y2: y2, x: x, y: y, relative: isRelative))
                }

            case "Q":
                if let x1 = parseNumber(), let y1 = parseNumber(),
                   let x = parseNumber(), let y = parseNumber() {
                    commands.append(.quadraticCurveTo(x1: x1, y1: y1, x: x, y: y, relative: isRelative))
                }

            case "T":
                if let x = parseNumber(), let y = parseNumber() {
                    commands.append(.smoothQuadraticCurveTo(x: x, y: y, relative: isRelative))
                }

            case "A":
                if let rx = parseNumber(), let ry = parseNumber(),
                   let angle = parseNumber(),
                   let largeArc = parseFlag(),
                   let sweep = parseFlag(),
                   let x = parseNumber(), let y = parseNumber() {
                    commands.append(.arcTo(rx: rx, ry: ry, angle: angle, largeArc: largeArc, sweep: sweep, x: x, y: y, relative: isRelative))
                }

            case "Z":
                commands.append(.closePath)

            default:
                break
            }
        }

        return commands
    }
}

// MARK: - Path Builder

struct PathBuilder {
    static func buildPath(
        from svgPath: String,
        scale: CGFloat,
        offsetX: CGFloat,
        offsetY: CGFloat
    ) -> Path {
        var path = Path()
        let commands = SVGPathParser.parse(svgPath)

        var currentPoint = CGPoint.zero
        var lastControlPoint: CGPoint?
        var startPoint = CGPoint.zero

        for command in commands {
            switch command {
            case .moveTo(let x, let y, let relative):
                let point = relative
                    ? CGPoint(x: currentPoint.x + x, y: currentPoint.y + y)
                    : CGPoint(x: x, y: y)
                let scaledPoint = CGPoint(x: point.x * scale + offsetX, y: point.y * scale + offsetY)
                path.move(to: scaledPoint)
                currentPoint = point
                startPoint = point
                lastControlPoint = nil

            case .lineTo(let x, let y, let relative):
                let point = relative
                    ? CGPoint(x: currentPoint.x + x, y: currentPoint.y + y)
                    : CGPoint(x: x, y: y)
                let scaledPoint = CGPoint(x: point.x * scale + offsetX, y: point.y * scale + offsetY)
                path.addLine(to: scaledPoint)
                currentPoint = point
                lastControlPoint = nil

            case .horizontalLineTo(let x, let relative):
                let point = relative
                    ? CGPoint(x: currentPoint.x + x, y: currentPoint.y)
                    : CGPoint(x: x, y: currentPoint.y)
                let scaledPoint = CGPoint(x: point.x * scale + offsetX, y: point.y * scale + offsetY)
                path.addLine(to: scaledPoint)
                currentPoint = point
                lastControlPoint = nil

            case .verticalLineTo(let y, let relative):
                let point = relative
                    ? CGPoint(x: currentPoint.x, y: currentPoint.y + y)
                    : CGPoint(x: currentPoint.x, y: y)
                let scaledPoint = CGPoint(x: point.x * scale + offsetX, y: point.y * scale + offsetY)
                path.addLine(to: scaledPoint)
                currentPoint = point
                lastControlPoint = nil

            case .curveTo(let x1, let y1, let x2, let y2, let x, let y, let relative):
                let control1 = relative
                    ? CGPoint(x: currentPoint.x + x1, y: currentPoint.y + y1)
                    : CGPoint(x: x1, y: y1)
                let control2 = relative
                    ? CGPoint(x: currentPoint.x + x2, y: currentPoint.y + y2)
                    : CGPoint(x: x2, y: y2)
                let end = relative
                    ? CGPoint(x: currentPoint.x + x, y: currentPoint.y + y)
                    : CGPoint(x: x, y: y)
                let scaledControl1 = CGPoint(x: control1.x * scale + offsetX, y: control1.y * scale + offsetY)
                let scaledControl2 = CGPoint(x: control2.x * scale + offsetX, y: control2.y * scale + offsetY)
                let scaledEnd = CGPoint(x: end.x * scale + offsetX, y: end.y * scale + offsetY)
                path.addCurve(to: scaledEnd, control1: scaledControl1, control2: scaledControl2)
                currentPoint = end
                lastControlPoint = control2

            case .smoothCurveTo(let x2, let y2, let x, let y, let relative):
                let control1 = lastControlPoint.map {
                    CGPoint(x: 2 * currentPoint.x - $0.x, y: 2 * currentPoint.y - $0.y)
                } ?? currentPoint
                let control2 = relative
                    ? CGPoint(x: currentPoint.x + x2, y: currentPoint.y + y2)
                    : CGPoint(x: x2, y: y2)
                let end = relative
                    ? CGPoint(x: currentPoint.x + x, y: currentPoint.y + y)
                    : CGPoint(x: x, y: y)
                let scaledControl1 = CGPoint(x: control1.x * scale + offsetX, y: control1.y * scale + offsetY)
                let scaledControl2 = CGPoint(x: control2.x * scale + offsetX, y: control2.y * scale + offsetY)
                let scaledEnd = CGPoint(x: end.x * scale + offsetX, y: end.y * scale + offsetY)
                path.addCurve(to: scaledEnd, control1: scaledControl1, control2: scaledControl2)
                currentPoint = end
                lastControlPoint = control2

            case .quadraticCurveTo(let x1, let y1, let x, let y, let relative):
                let control = relative
                    ? CGPoint(x: currentPoint.x + x1, y: currentPoint.y + y1)
                    : CGPoint(x: x1, y: y1)
                let end = relative
                    ? CGPoint(x: currentPoint.x + x, y: currentPoint.y + y)
                    : CGPoint(x: x, y: y)
                let scaledControl = CGPoint(x: control.x * scale + offsetX, y: control.y * scale + offsetY)
                let scaledEnd = CGPoint(x: end.x * scale + offsetX, y: end.y * scale + offsetY)
                path.addQuadCurve(to: scaledEnd, control: scaledControl)
                currentPoint = end
                lastControlPoint = control

            case .smoothQuadraticCurveTo(let x, let y, let relative):
                let control = lastControlPoint.map {
                    CGPoint(x: 2 * currentPoint.x - $0.x, y: 2 * currentPoint.y - $0.y)
                } ?? currentPoint
                let end = relative
                    ? CGPoint(x: currentPoint.x + x, y: currentPoint.y + y)
                    : CGPoint(x: x, y: y)
                let scaledControl = CGPoint(x: control.x * scale + offsetX, y: control.y * scale + offsetY)
                let scaledEnd = CGPoint(x: end.x * scale + offsetX, y: end.y * scale + offsetY)
                path.addQuadCurve(to: scaledEnd, control: scaledControl)
                currentPoint = end
                lastControlPoint = control

            case .arcTo(_, _, _, _, _, let x, let y, let relative):
                let end = relative
                    ? CGPoint(x: currentPoint.x + x, y: currentPoint.y + y)
                    : CGPoint(x: x, y: y)
                let scaledEnd = CGPoint(x: end.x * scale + offsetX, y: end.y * scale + offsetY)
                path.addLine(to: scaledEnd)
                currentPoint = end
                lastControlPoint = nil

            case .closePath:
                path.closeSubpath()
                currentPoint = startPoint
                lastControlPoint = nil
            }
        }

        return path
    }
}

// MARK: - Body ViewBox Geometry

struct BodyViewBox {
    let origin: CGPoint
    let size: CGSize

    var rect: CGRect {
        CGRect(origin: origin, size: size)
    }

    // Male ViewBoxes (from Wikimedia Commons / MuscleWiki SVG space)
    static let maleFront = BodyViewBox(origin: CGPoint(x: 0, y: 95), size: CGSize(width: 727, height: 1280))
    static let maleBack  = BodyViewBox(origin: CGPoint(x: 718, y: 95), size: CGSize(width: 727, height: 1280))
    static let maleBoth  = BodyViewBox(origin: CGPoint(x: 0, y: 95), size: CGSize(width: 1445, height: 1280))

    // Female ViewBoxes
    static let femaleFront = BodyViewBox(origin: CGPoint(x: 0, y: 0), size: CGSize(width: 650, height: 1450))
    static let femaleBack  = BodyViewBox(origin: CGPoint(x: 823, y: 0), size: CGSize(width: 650, height: 1450))
    static let femaleBoth  = BodyViewBox(origin: CGPoint(x: 0, y: 0), size: CGSize(width: 1473, height: 1450))
}

// MARK: - Anatomical Body Slugs

enum BodySlug: String, CaseIterable, Identifiable {
    case abs
    case biceps
    case calves
    case chest
    case deltoids
    case feet
    case forearm
    case gluteal
    case hamstring
    case hands
    case hair
    case head
    case knees
    case lowerBack = "lower-back"
    case obliques
    case quadriceps
    case tibialis
    case trapezius
    case triceps
    case upperBack = "upper-back"
    case rotatorCuff = "rotator-cuff"
    case serratus
    case rhomboids
    case ankles
    case adductors
    case neck
    case hipFlexors = "hip-flexors"
    case upperChest = "upper-chest"
    case lowerChest = "lower-chest"
    case innerQuad = "inner-quad"
    case outerQuad = "outer-quad"
    case upperAbs = "upper-abs"
    case lowerAbs = "lower-abs"
    case frontDeltoid = "front-deltoid"
    case rearDeltoid = "rear-deltoid"
    case upperTrapezius = "upper-trapezius"
    case lowerTrapezius = "lower-trapezius"

    var id: String { rawValue }

    var isStructuralBodyPart: Bool {
        switch self {
        case .head, .hair, .neck, .hands, .feet, .ankles, .knees:
            return true
        default:
            return false
        }
    }

    var muscleRegion: MuscleRegion? {
        switch self {
        case .chest, .upperChest, .lowerChest:
            return .chest
        case .upperBack, .trapezius, .upperTrapezius, .lowerTrapezius, .rhomboids, .rotatorCuff:
            return .upperBack
        case .lowerBack:
            return .lowerBack
        case .deltoids, .frontDeltoid, .rearDeltoid:
            return .shoulders
        case .biceps:
            return .biceps
        case .triceps:
            return .triceps
        case .forearm:
            return .forearms
        case .abs, .upperAbs, .lowerAbs:
            return .abs
        case .obliques, .serratus:
            return .obliques
        case .quadriceps, .innerQuad, .outerQuad, .hipFlexors, .adductors:
            return .quads
        case .hamstring:
            return .hamstrings
        case .gluteal:
            return .glutes
        case .calves, .tibialis:
            return .calves
        default:
            return nil
        }
    }
}

// MARK: - Body Part Path Data Model

struct BodyPartPathData {
    let slug: BodySlug
    let common: [String]
    let left: [String]
    let right: [String]

    init(slug: BodySlug, common: [String] = [], left: [String] = [], right: [String] = []) {
        self.slug = slug
        self.common = common
        self.left = left
        self.right = right
    }

    var allPaths: [String] {
        common + left + right
    }
}

// MARK: - Body Map Perspectives & Provider

enum BodyMapPerspective: String, CaseIterable, Identifiable {
    case both = "Dual View"
    case front = "Anterior"
    case back = "Posterior"

    var id: String { rawValue }
}

struct BodyPathProvider {
    static func paths(perspective: BodyMapPerspective) -> [BodyPartPathData] {
        switch perspective {
        case .both:
            return MaleFrontPaths.paths + MaleBackPaths.paths
        case .front:
            return MaleFrontPaths.paths
        case .back:
            return MaleBackPaths.paths
        }
    }

    static func viewBox(perspective: BodyMapPerspective) -> BodyViewBox {
        switch perspective {
        case .both:
            return .maleBoth
        case .front:
            return .maleFront
        case .back:
            return .maleBack
        }
    }
}
