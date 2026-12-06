import SwiftUI

struct QuestionPrompt: View {
    let value: String

    var body: some View {
        if value.hasPrefix("shape:") || value.hasPrefix("logo:") {
            let key = String(value.split(separator: ":").last ?? "")
            Canvas { context, size in
                let box = CGRect(x: (size.width - 200) / 2, y: 3, width: 200, height: 120)
                if value.hasPrefix("shape:") { shape(key, in: box, context: context) }
                else { logo(key, in: box, context: context) }
            }
            .frame(height: 126)
            .background(.white, in: RoundedRectangle(cornerRadius: 17))
            .accessibilityLabel(clue(key))
        } else {
            Text(value)
                .font(.system(.title2, design: .rounded, weight: .black))
                .padding(.vertical, 9)
        }
    }

    private func shape(_ key: String, in box: CGRect, context: GraphicsContext) {
        let parts: [[(Double, Double)]]
        switch key {
        case "australia":
            parts = [[(8,53),(17,46),(28,44),(39,27),(49,23),(57,29),(64,23),(76,26),(79,40),(87,42),(92,33),(93,15),(101,28),(105,44),(121,57),(130,71),(123,89),(110,99),(101,95),(95,89),(85,91),(75,83),(53,81),(38,88),(21,86),(12,72)],[(110,103),(120,106),(116,115),(110,112)]]
        case "italy":
            parts = [[(61,8),(78,11),(88,22),(82,31),(77,32),(85,55),(96,69),(112,80),(107,88),(99,82),(95,98),(88,103),(87,96),(90,78),(75,68),(66,51),(59,37),(48,40),(42,26),(47,12)],[(58,95),(81,97),(79,109),(70,110)],[(41,63),(47,68),(44,86),(38,84),(37,70)]]
        case "chile":
            parts = [[(70,4),(83,10),(85,24),(83,39),(79,51),(81,60),(76,78),(79,91),(88,101),(102,106),(106,115),(94,116),(80,110),(69,99),(65,83),(67,67),(70,53),(70,37),(67,20)]]
        case "iceland":
            parts = [[(22,44),(35,31),(30,26),(44,29),(47,21),(61,32),(73,32),(77,23),(82,38),(94,31),(99,39),(113,34),(124,38),(137,50),(131,58),(141,63),(135,75),(122,79),(109,90),(91,91),(80,103),(58,99),(46,90),(27,91),(35,76),(20,78),(30,68),(17,57),(37,49)]]
        case "madagascar":
            parts = [[(93,7),(101,22),(98,31),(107,40),(104,51),(99,58),(94,73),(90,89),(81,106),(72,115),(60,109),(57,96),(63,85),(62,71),(72,57),(76,47),(82,38),(84,21)]]
        default:
            parts = [[(36,23),(64,25),(79,21),(90,23),(104,19),(121,36),(117,51),(108,48),(113,68),(121,86),(137,99),(36,99)]]
        }
        for part in parts {
            var path = Path()
            for (index, coordinate) in part.enumerated() {
                let point = CGPoint(x: box.minX + 25 + coordinate.0, y: box.minY + coordinate.1)
                if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
            }
            path.closeSubpath()
            context.fill(path, with: .color(violet))
        }
    }

    private func logo(_ key: String, in box: CGRect, context: GraphicsContext) {
        let x = box.midX
        let y = box.midY
        switch key {
        case "rings":
            for index in 0..<4 {
                let ring = CGRect(x: x - 80 + CGFloat(index) * 37, y: y - 25, width: 50, height: 50)
                context.stroke(Path(ellipseIn: ring), with: .color(ink), lineWidth: 5)
            }
        case "target":
            for radius in [44.0, 30, 16] {
                context.fill(Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: 2 * radius, height: 2 * radius)),
                             with: .color(radius == 30 ? .white : .red))
            }
        case "diamonds":
            let vectors = [[(0.0, 0.0),(-12,-23),(0,-48),(12,-23)],[(0,0),(-14,22),(-42,23),(-28,1)],[(0,0),(14,22),(42,23),(28,1)]]
            for diamond in vectors {
                var path = Path()
                path.addLines(diamond.map { CGPoint(x: x + $0.0, y: y + $0.1) })
                path.closeSubpath()
                context.fill(path, with: .color(.red))
            }
        case "windows":
            let colors: [Color] = [.red, .green, .blue, .orange]
            for index in colors.indices {
                let rect = CGRect(x: x - 37 + CGFloat(index % 2) * 39, y: y - 37 + CGFloat(index / 2) * 39, width: 35, height: 35)
                context.fill(Path(rect), with: .color(colors[index]))
            }
        case "swirl":
            context.fill(Path(ellipseIn: CGRect(x: x - 44, y: y - 44, width: 88, height: 88)), with: .color(.green))
            for index in 0..<3 {
                let height = y - 12 + CGFloat(index) * 12
                var wave = Path()
                wave.move(to: CGPoint(x: x - 25 + CGFloat(index) * 3, y: height))
                wave.addQuadCurve(to: CGPoint(x: x + 25 - CGFloat(index) * 3, y: height + 8),
                                  control: CGPoint(x: x + 4, y: height - 15))
                context.stroke(wave, with: .color(ink), style: StrokeStyle(lineWidth: 5, lineCap: .round))
            }
        default:
            var shell = Path()
            shell.move(to: CGPoint(x: x - 18, y: y + 35))
            shell.addQuadCurve(to: CGPoint(x: x + 18, y: y + 35), control: CGPoint(x: x, y: y + 58))
            shell.addLine(to: CGPoint(x: x + 42, y: y + 12))
            shell.addQuadCurve(to: CGPoint(x: x - 42, y: y + 12), control: CGPoint(x: x, y: y - 82))
            shell.closeSubpath()
            context.fill(shell, with: .color(lemon))
            context.stroke(shell, with: .color(.red), lineWidth: 6)
            for offset in [-25.0, -12, 0, 12, 25] {
                var line = Path()
                line.move(to: CGPoint(x: x, y: y + 30))
                line.addLine(to: CGPoint(x: x + offset, y: y - 22 + abs(offset) / 3))
                context.stroke(line, with: .color(.red), lineWidth: 2)
            }
        }
    }

    private func clue(_ key: String) -> String {
        switch key {
        case "australia": return "A broad coastline with a northern gulf and a separate island just southeast"
        case "italy": return "A boot-shaped peninsula with an island at the toe"
        case "chile": return "A long narrow strip, widening into islands toward the south"
        case "iceland": return "A low, jagged island with several peninsulas on the northwest side"
        case "madagascar": return "A long diagonal island with a pointed northern tip"
        case "egypt": return "A squarish outline with a stepped northeast peninsula and an almost straight south border"
        case "rings": return "Four linked rings horizontally"
        case "target": return "A red and white bullseye"
        case "diamonds": return "Three red diamonds touching at the center"
        case "windows": return "A four-pane square in red, green, blue, and orange"
        case "swirl": return "Three dark curved lines on a green circle"
        default: return "A yellow scallop shell outlined in red"
        }
    }
}
