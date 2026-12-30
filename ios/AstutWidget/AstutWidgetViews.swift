import CoreText
import SwiftUI
import WidgetKit

// The widgets' drawing, and nothing else: no storage, no timeline, no link of
// their own. The extension feeds it what the app wrote down; the preview tool
// (tool/widget_previews) feeds it the same and renders it to pictures, so the
// widgets can be seen without a phone.
//
// One look, the app's: a card on a widget is the app's card, its subject's
// mark and name over the question, the question in the display face on the
// subject's colour. The three dark widgets — the streak, today's five,
// Explore — open on the same row, so all of them line up beside each other.

// MARK: - What the server may tune

/// The widgets' own numbers, which the server can move without a build
/// (`widget.*` in the remote document; docs/REMOTE.md). The app hands over
/// the ones in force with everything else; these are the build's, for a
/// widget the app has not spoken to yet.
struct Knobs: Equatable {
  /// How large a question may be set, in points: on the small card, the
  /// medium and the large, on a card among others (Explore's, and the five
  /// one above the other), and on the Lock Screen.
  var small: CGFloat = 21
  var medium: CGFloat = 26
  var large: CGFloat = 38
  var tile: CGFloat = 18
  var lock: CGFloat = 16
  /// And how small, before it is cut: under this it ends on a whole word.
  var least: CGFloat = 12
  /// The height of a line, in hundredths of its size.
  var air: CGFloat = 108
  /// How near the widget's edge a long question may come, in points.
  var edge: CGFloat = 12
  /// The size of the subject's name, in points; 0 leaves the row out.
  var head: CGFloat = 13
  /// The size of the line at the foot, in points; 0 leaves it out.
  var foot: CGFloat = 12
  /// What the foot ends on: 0 nothing, 1 the five as dots, 2 the app's name.
  var footEnd = 1
  /// How strong the colour of a card still to read is, in hundredths.
  var waiting: CGFloat = 20
  /// How strong the small prints in white are, in hundredths: the cards'
  /// own number in the app (`cards.smallPrint`).
  var print: CGFloat = 95
  /// The hours from one turn of Explore's cards to the next.
  var hours = 3
  /// Whether the card widget turns to Explore's cards once the five are read.
  var explore = true

  init() {}

  /// As the app hands them over: a JSON object of whole numbers. One left
  /// out, or past what a widget can be drawn with, keeps the build's.
  init(json: String) {
    let given =
      (try? JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any]) ?? [:]
    func number(_ key: String, _ build: CGFloat, _ range: ClosedRange<Double>) -> CGFloat {
      guard let n = (given[key] as? NSNumber)?.doubleValue, range.contains(n) else { return build }
      return CGFloat(n)
    }
    small = number("small", small, 12...40)
    medium = number("medium", medium, 12...48)
    large = number("large", large, 12...64)
    tile = number("tile", tile, 11...32)
    lock = number("lock", lock, 11...22)
    least = number("least", least, 10...20)
    air = number("air", air, 95...140)
    edge = number("edge", edge, 6...24)
    head = number("head", head, 0...20)
    foot = number("foot", foot, 0...18)
    footEnd = Int(number("footEnd", CGFloat(footEnd), 0...2))
    waiting = number("waiting", waiting, 0...100)
    print = number("print", print, 40...100)
    hours = Int(number("hours", CGFloat(hours), 1...24))
    explore = number("explore", 1, 0...1) == 1
  }
}

// MARK: - Type

/// The app's two faces, with the axes set the way the app sets them.
///
/// Both files are variable fonts whose default instance is not the one
/// wanted (Fraunces opens at 9pt Black, Figtree at Light), so every size is
/// asked for with its weight, and Fraunces with its optical size and the
/// same softness the app uses. When the fonts are not there, a serif every
/// phone has and the system's own sans stand in.
enum AstutType {
  static func fraunces(_ size: CGFloat, weight: CGFloat = 600) -> Font {
    Font(display(size, weight: weight))
  }

  static func figtree(_ size: CGFloat, weight: CGFloat = 600) -> Font {
    guard let face = variable("Figtree-Light", size, ["wght": weight]) else {
      return .system(size: size, weight: weight >= 650 ? .bold : .semibold)
    }
    return Font(face)
  }

  /// The display face itself, which the questions are measured with.
  static func display(_ size: CGFloat, weight: CGFloat = 600) -> CTFont {
    variable(
      "Fraunces-9ptBlack", size,
      ["wght": weight, "opsz": min(max(size, 9), 144), "SOFT": 30, "WONK": 0])
      ?? CTFontCreateWithName("Georgia-Bold" as CFString, size, nil)
  }

  /// The text face itself, to measure a row by.
  static func text(_ size: CGFloat) -> CTFont {
    variable("Figtree-Light", size, ["wght": 600])
      ?? CTFontCreateUIFontForLanguage(.system, size, nil)
      ?? CTFontCreateWithName("Helvetica" as CFString, size, nil)
  }

  /// How wide [text] is on one line in [face].
  static func wide(_ text: String, in face: CTFont) -> CGFloat {
    let set = NSAttributedString(
      string: text, attributes: [NSAttributedString.Key(kCTFontAttributeName as String): face])
    return CGFloat(
      CTLineGetTypographicBounds(CTLineCreateWithAttributedString(set), nil, nil, nil))
  }

  private static let made = NSCache<NSString, CTFont>()

  private static func tag(_ axis: String) -> Int {
    axis.utf8.reduce(0) { ($0 << 8) | Int($1) }
  }

  private static func variable(
    _ name: String, _ size: CGFloat, _ axes: [String: CGFloat]
  ) -> CTFont? {
    let key = "\(name) \(size) \(axes["wght"] ?? 0)" as NSString
    if let font = made.object(forKey: key) { return font }
    var variation: [NSNumber: NSNumber] = [:]
    for (axis, value) in axes {
      variation[NSNumber(value: tag(axis))] = NSNumber(value: Double(value))
    }
    let attributes: [CFString: Any] = [
      kCTFontNameAttribute: name,
      kCTFontVariationAttribute: variation,
    ]
    let descriptor = CTFontDescriptorCreateWithAttributes(attributes as CFDictionary)
    let font = CTFontCreateWithFontDescriptor(descriptor, size, nil)
    let family = String(name.prefix { $0 != "-" })
    guard (CTFontCopyPostScriptName(font) as String).hasPrefix(family) else { return nil }
    made.setObject(font, forKey: key)
    return font
  }
}

// MARK: - A question, whole

/// A question in the display face, broken into the lines it is drawn in: what
/// was measured is what stands on the widget.
struct Setting {
  let text: String
  let lines: [String]
  let size: CGFloat
  /// The height of a line.
  let pitch: CGFloat
  /// Whether all of it stands.
  let whole: Bool

  var height: CGFloat { CGFloat(lines.count) * pitch }
}

/// Sets a question as large as its room takes, as the app's cards do
/// (lib/widgets/scaled_text.dart), and never cuts one that can stand whole.
enum Typeset {
  /// The app's own tracking (lib/widgets/pill_card.dart) from the least size
  /// a card there is set at; under it, less and less, or small letters clot.
  static func tracking(_ size: CGFloat) -> CGFloat {
    size >= 21 ? -0.4 - 0.028 * size : -0.15 - 0.093 * max(0, size - 12)
  }

  /// The lines [text] breaks into at [size], or nil where a word of it is
  /// wider than the line and would be broken in the middle. A word in two
  /// parts, "well-tuned" or "8-inch", is kept on one line where it can be,
  /// unless [splitting] says the room is worth more.
  static func lines(
    _ text: String, size: CGFloat, width: CGFloat, splitting: Bool = false
  ) -> [String]? {
    let set = NSAttributedString(
      string: text,
      attributes: [
        NSAttributedString.Key(kCTFontAttributeName as String): AstutType.display(size),
        NSAttributedString.Key(kCTKernAttributeName as String): tracking(size),
      ])
    let setter = CTTypesetterCreateWithAttributedString(set)
    let all = text as NSString
    var out: [String] = []
    var at = 0
    while at < all.length {
      let count = CTTypesetterSuggestLineBreak(setter, at, Double(width))
      guard count > 0 else { return nil }
      let end = splitting ? at + count : together(all, from: at, to: at + count)
      if end < all.length && !mayEnd(all, at: end) { return nil }
      out.append(
        all.substring(with: NSRange(location: at, length: end - at))
          .trimmingCharacters(in: .whitespacesAndNewlines))
      at = end
    }
    return out
  }

  /// The end of a line suggested at [end], or the space before it where that
  /// is a hyphen in the middle of a word.
  private static func together(_ text: NSString, from start: Int, to end: Int) -> Int {
    guard end < text.length, end - start > 2, text.character(at: end - 1) == 0x2D else {
      return end
    }
    let space = text.range(
      of: " ", options: .backwards, range: NSRange(location: start, length: end - start))
    return space.location == NSNotFound ? end : space.location + 1
  }

  /// Whether a line may end at [i]: after a space or a dash, or anywhere in a
  /// script written without spaces.
  private static func mayEnd(_ text: NSString, at i: Int) -> Bool {
    let last = text.character(at: i - 1)
    if last >= 0x2E80 { return true }
    switch last {
    case 0x20, 0x09, 0x0A, 0xA0, 0x2009, 0x200B: return true
    case 0x2D, 0x2F, 0x2010...0x2015, 0x2026: return true
    default: return false
    }
  }

  /// [text] at the largest size, from [most] down to [least], at which all of
  /// it stands in [room]; nil where none does.
  static func fit(
    _ text: String, in room: CGSize, from most: CGFloat, to least: CGFloat, air: CGFloat
  ) -> Setting? {
    guard room.width > 20, room.height > 8, !text.isEmpty else { return nil }
    var size = max(most, least)
    while true {
      let pitch = size * air
      if pitch <= room.height, let lines = lines(text, size: size, width: room.width - 1),
        CGFloat(lines.count) * pitch <= room.height + 0.01
      {
        return Setting(text: text, lines: lines, size: size, pitch: pitch, whole: true)
      }
      if size <= least { return nil }
      size = max(least, size - 0.5)
    }
  }

  /// As much of [text] as stands in [room] at [size]: all of it, if breaking
  /// a word at its hyphen is enough, or else up to a whole word that can end
  /// a line — never "…of the…".
  static func cut(_ text: String, in room: CGSize, size: CGFloat, air: CGFloat) -> Setting {
    let pitch = size * air
    let most = max(1, Int((room.height + 0.01) / pitch))
    if let lines = lines(text, size: size, width: room.width - 1, splitting: true),
      lines.count <= most
    {
      return Setting(text: text, lines: lines, size: size, pitch: pitch, whole: true)
    }
    var words = text.split(separator: " ").map(String.init)
    while words.count > 1 {
      words.removeLast()
      while words.count > 1, let last = words.last, loose.contains(last.lowercased()) {
        words.removeLast()
      }
      let kept = words.joined(separator: " ")
        .trimmingCharacters(in: CharacterSet(charactersIn: " ,;:.–—-(“\"'"))
      if let lines = lines(kept + "…", size: size, width: room.width - 1, splitting: true),
        lines.count <= most
      {
        return Setting(text: text, lines: lines, size: size, pitch: pitch, whole: false)
      }
    }
    let lines = lines(text, size: size, width: room.width - 1) ?? [text]
    return Setting(
      text: text, lines: Array(lines.prefix(most)), size: size, pitch: pitch,
      whole: lines.count <= most)
  }

  /// Words that leave a sentence hanging when they end it.
  private static let loose: Set<String> = [
    "a", "an", "the", "of", "to", "in", "on", "at", "by", "for", "from", "with", "and", "or",
    "but", "is", "are", "was", "were", "its", "it", "his", "her", "their", "that", "than", "as",
    "into", "so", "if", "who", "which", "what", "when", "how", "why", "does", "do", "did", "can",
    "could", "would", "will", "every", "each", "one", "two", "no", "not", "just", "only",
  ]
}

/// A set question, drawn line by line. A voice reads it whole.
struct Words: View {
  let set: Setting
  let color: Color

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      ForEach(Array(set.lines.enumerated()), id: \.offset) { _, line in
        Text(line)
          .font(AstutType.fraunces(set.size))
          .tracking(Typeset.tracking(set.size))
          .foregroundColor(color)
          .lineLimit(1)
          .fixedSize()
          .frame(height: set.pitch)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(Text(set.text))
  }
}

// MARK: - Colour

/// A colour as the app writes it, "#RRGGBB".
struct Paint: Equatable {
  let red: Double
  let green: Double
  let blue: Double

  init(_ red: Double, _ green: Double, _ blue: Double) {
    self.red = red / 255
    self.green = green / 255
    self.blue = blue / 255
  }

  /// [hex], or [fallback] where it is no colour.
  init(hex: String, fallback: Paint) {
    var s = hex.trimmingCharacters(in: .whitespaces)
    if s.hasPrefix("#") { s.removeFirst() }
    guard s.count == 6, let v = UInt64(s, radix: 16) else {
      self = fallback
      return
    }
    self.init(Double((v >> 16) & 0xFF), Double((v >> 8) & 0xFF), Double(v & 0xFF))
  }

  var color: Color { Color(red: red, green: green, blue: blue) }

  /// How light it is to the eye, from 0 to 1.
  var luminance: Double {
    func linear(_ c: Double) -> Double {
      c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
    }
    return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
  }

  /// It a step quieter, for the small prints, as the app has them
  /// (lib/widgets/small_print.dart): a dark ink may fade to [alpha]; white
  /// has nothing to spare and keeps [print] hundredths of itself.
  func quiet(_ alpha: Double, print: CGFloat) -> Color {
    color.opacity(luminance > 0.97 ? max(alpha, Double(print) / 100) : alpha)
  }

  static let white = Paint(255, 255, 255)
  static let ink = Paint(16, 16, 12)
  /// The app's paper at night, a shade off black so a widget reads as a
  /// thing on the screen rather than a hole in it.
  static let night = Paint(20, 20, 22)
  /// The app's cream: its ink on the dark ground.
  static let cream = Paint(242, 241, 236)
  /// The ground of a hard card, which wears its colour as a ring
  /// (lib/widgets/hard_ring.dart).
  static let hard = Paint(11, 11, 13)
  /// The streak's flame, as in the app.
  static let flame = Paint(255, 122, 26)
}

/// How the phone is showing the widget.
enum Look {
  /// In its own colours, on its own ground.
  case full
  /// In one tint of the phone's choosing, the ground taken away: a tinted or
  /// a clear Home Screen, the Lock Screen. Only how opaque things are says
  /// anything here.
  case tinted
  /// In its own colours with the ground taken away: StandBy, which is black.
  case bare
}

/// Two of the paywall's lights — violet from the top corner, teal beside
/// it — on the night ground, so the dark widgets belong to the same app as
/// the screen they open. The yellow stays on the paywall: that dim, on a
/// ground this small, reads as a smudge rather than a light.
struct AstutLights: View {
  var body: some View {
    GeometryReader { box in
      let w = box.size.width
      let h = box.size.height
      ZStack {
        // The ground is not blurred with the lights, or its edges would
        // go soft and let the wallpaper through.
        Paint.night.color
        ZStack {
          Ellipse()
            .fill(Color(red: 45 / 255, green: 224 / 255, blue: 210 / 255).opacity(0.3))
            .frame(width: w * 0.7, height: w * 0.4)
            .position(x: w * 0.2, y: -h * 0.05)
          Ellipse()
            .fill(Color(red: 139 / 255, green: 108 / 255, blue: 1).opacity(0.5))
            .frame(width: w, height: w * 0.7)
            .position(x: w * 0.9, y: h * 0.05)
        }
        .blur(radius: w * 0.18)
      }
    }
  }
}

// MARK: - Marks

/// A drawing of the app's (AstutMarks.swift) at the size of its box.
struct MarkShape: Shape {
  let drawing: String

  func path(in rect: CGRect) -> Path {
    let k = min(rect.width, rect.height) / 24
    var path = Path()
    var numbers: [CGFloat] = []
    var command: Character = " "
    var number = ""

    func take() {
      if let v = Double(number) { numbers.append(CGFloat(v)) }
      number = ""
    }
    func point(_ i: Int) -> CGPoint {
      CGPoint(x: rect.minX + numbers[i] * k, y: rect.minY + numbers[i + 1] * k)
    }
    func draw() {
      switch command {
      case "M" where numbers.count >= 2: path.move(to: point(0))
      case "L" where numbers.count >= 2: path.addLine(to: point(0))
      case "C" where numbers.count >= 6:
        path.addCurve(to: point(4), control1: point(0), control2: point(2))
      case "Z": path.closeSubpath()
      default: break
      }
      numbers = []
    }
    for c in drawing {
      switch c {
      case "M", "L", "C", "Z":
        take()
        draw()
        command = c
      case " ": take()
      default: number.append(c)
      }
    }
    take()
    draw()
    return path
  }
}

/// A subject's mark, in line as the app draws it, or one of the app's own
/// icons, solid. Nothing for a subject this build has no drawing of.
struct MarkView: View {
  let name: String
  let size: CGFloat

  static func has(_ name: String) -> Bool {
    AstutMarks.lines[name] != nil || AstutMarks.solids[name] != nil
  }

  var body: some View {
    if let line = AstutMarks.lines[name] {
      MarkShape(drawing: line)
        .stroke(
          style: StrokeStyle(
            lineWidth: size / 24 * CGFloat(AstutMarks.stroke), lineCap: .round, lineJoin: .round)
        )
        .frame(width: size, height: size)
    } else if let solid = AstutMarks.solids[name] {
      MarkShape(drawing: solid)
        .fill(style: FillStyle(eoFill: name == "explore"))
        .frame(width: size, height: size)
    }
  }
}

extension View {
  /// Part of what a tinted Home Screen draws in the reader's colour.
  @ViewBuilder
  func accented() -> some View {
    if #available(iOS 16.0, macOS 13.0, *) {
      self.widgetAccentable()
    } else {
      self
    }
  }
}

/// The row every widget opens on: a mark and a name, and what stands at its
/// end, if anything.
struct Head: View {
  let mark: String
  let name: String
  /// The name's size; the mark stands three points taller.
  let size: CGFloat
  let color: Color
  var markColor: Color? = nil
  /// The end of the row, the first of these that leaves the name whole.
  var ends: [String] = []
  var endColor: Color = .clear
  /// The room the row has, to choose the end by.
  var width: CGFloat = 0

  static func tall(_ size: CGFloat) -> CGFloat { size > 0 ? size + 3 : 0 }

  var body: some View {
    HStack(spacing: 0) {
      if MarkView.has(mark) {
        MarkView(name: mark, size: Head.tall(size))
          .foregroundColor(markColor ?? color)
          // The drawings keep a little air at their left: taken off, the
          // mark stands over the question's first letter.
          .padding(.leading, -1.5)
          .padding(.trailing, 6)
          .accessibilityHidden(true)
      }
      Text(name)
        .font(AstutType.figtree(size, weight: 600))
        .foregroundColor(color)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
      Spacer(minLength: 8)
      if let end = end {
        Text(end)
          .font(AstutType.figtree(size, weight: 600))
          .foregroundColor(endColor)
          .lineLimit(1)
          .fixedSize()
      }
    }
    .frame(height: Head.tall(size))
  }

  private var end: String? {
    let face = AstutType.text(size)
    let taken =
      (MarkView.has(mark) ? Head.tall(size) + 4.5 : 0) + AstutType.wide(name, in: face) + 12
    return ends.first { taken + AstutType.wide($0, in: face) <= width } ?? ends.last
  }
}

// MARK: - Links

/// A card on a widget that opens that very card in the app. A medium or a
/// large widget can hold a link for each card on it; a small one is a
/// single tap, named by the widget itself, and the previews have no app to
/// open — both pass nil, and the card is drawn the same either way.
struct CardLink<Content: View>: View {
  let url: URL?
  @ViewBuilder let content: () -> Content

  var body: some View {
    if let url {
      Link(destination: url) { content() }
    } else {
      content()
    }
  }
}

// MARK: - A card

/// A card as the widgets are handed it.
struct WidgetCard: Equatable {
  /// The card, by id, which is what a tap on it opens.
  var id = ""
  /// Its subject's name in the reader's language.
  var topic = ""
  /// And the one the bank files it under, which finds its mark.
  var subject = ""
  /// Its subject's colour, and the ink that reads on it.
  var color = Paint.night
  var ink = Paint.white
  var question = ""
  /// A hard card, dark and ringed in its colour, as the app draws one.
  var hard = false
  var read = false
  /// Where a tap on it goes; nil where the widget cannot hold a link.
  var link: URL? = nil
}

/// What a card is drawn in, by how the phone shows the widget.
struct Dress {
  /// Its ground, and the ring round it; nil for none of its own.
  let ground: Paint?
  let ring: Paint?
  let ink: Paint
  /// The subject's mark and name.
  let head: Color

  init(_ card: WidgetCard, _ look: Look, _ knobs: Knobs) {
    switch look {
    case .full where card.hard:
      ground = .hard
      ring = card.color
      ink = .cream
      head = card.color.color
    case .full:
      ground = card.color
      ring = nil
      ink = card.ink
      head = card.ink.quiet(0.72, print: knobs.print)
    case .tinted:
      ground = nil
      ring = nil
      ink = .white
      head = Paint.white.quiet(0.72, print: knobs.print)
    case .bare:
      ground = nil
      ring = nil
      ink = .cream
      // The colour the ground took with it, kept on the subject.
      head = card.color.luminance > 0.1 ? card.color.color : Paint.cream.color.opacity(0.92)
    }
  }
}

/// The ground of a card that fills its widget.
struct CardGround: View {
  let card: WidgetCard

  var body: some View {
    let dress = Dress(card, .full, Knobs())
    let ground = (dress.ground ?? .night).color
    if let ring = dress.ring {
      // The ring's colour to the very edge, and the dark inside it, so that
      // none of the dark shows round the ring's own corners.
      ZStack {
        ring.color
        ContainerRelativeShape().inset(by: 2).fill(ground)
      }
    } else {
      ground
    }
  }
}

/// The line at a card's foot.
struct Foot {
  var text = ""
  /// The icon before it: "streak", "check", "explore", or none.
  var mark = ""
  /// The day's five, read or not, for the end of the line; empty for none.
  var dots: [Bool] = []
}

/// One way of laying a card out. They are tried in order, and the first that
/// holds the question whole is the one drawn, so what is decoration makes
/// room before a word is lost.
struct Step {
  var edge: CGFloat
  var head = true
  var foot = false
  /// How small the question may get before the next way is tried.
  var least: CGFloat
  var air: CGFloat? = nil
}

/// How a card came to be laid out.
struct Plan {
  let step: Step
  let words: Setting
  /// The room between the head and the foot.
  let room: CGSize

  static func gap(_ step: Step) -> CGFloat { step.edge <= 12 ? 6 : 8 }

  static func of(
    _ question: String, in size: CGSize, most: CGFloat, steps: [Step], knobs: Knobs
  ) -> Plan {
    func room(_ step: Step) -> CGSize {
      let head = step.head && knobs.head > 0 ? Head.tall(knobs.head) + gap(step) : 0
      let foot = step.foot && knobs.foot > 0 ? knobs.foot + 3 + 7 : 0
      return CGSize(
        width: size.width - 2 * step.edge, height: size.height - 2 * step.edge - head - foot)
    }
    for step in steps {
      if let words = Typeset.fit(
        question, in: room(step), from: most, to: step.least,
        air: (step.air ?? knobs.air) / 100)
      {
        return Plan(step: step, words: words, room: room(step))
      }
    }
    let last = steps.last ?? Step(edge: 16, least: knobs.least)
    return Plan(
      step: last,
      words: Typeset.cut(
        question, in: room(last), size: last.least, air: (last.air ?? knobs.air) / 100),
      room: room(last))
  }
}

/// A card: its subject over its question, as large as the room takes, and a
/// line at the foot when the question leaves it the room.
struct CardFace: View {
  let card: WidgetCard
  let size: CGSize
  let most: CGFloat
  let steps: [Step]
  var foot = Foot()
  var look = Look.full
  var knobs = Knobs()
  /// How much of the room left over stands above the question. The app sets
  /// one above the middle, where the eye lands on a page.
  var above: CGFloat = 0.33

  var body: some View {
    let plan = Plan.of(card.question, in: size, most: most, steps: steps, knobs: knobs)
    let dress = Dress(card, look, knobs)
    let headed = plan.step.head && knobs.head > 0
    let footed = plan.step.foot && knobs.foot > 0
    VStack(alignment: .leading, spacing: 0) {
      if headed {
        Head(
          mark: card.subject, name: card.topic.isEmpty ? "Astute" : card.topic,
          size: knobs.head, color: dress.head
        )
        .accented()
        .padding(.bottom, Plan.gap(plan.step))
      }
      Words(set: plan.words, color: dress.ink.color)
        .padding(.top, max(0, plan.room.height - plan.words.height) * above)
      Spacer(minLength: 0)
      if footed {
        FootRow(
          foot: foot, ink: dress.ink, knobs: knobs, width: plan.room.width,
          wide: size.width > 240)
      }
    }
    .padding(plan.step.edge)
    .frame(width: size.width, height: size.height, alignment: .topLeading)
  }
}

/// The foot itself: the streak, the day done, or where the card is from, and
/// at its end the day's five.
struct FootRow: View {
  let foot: Foot
  let ink: Paint
  let knobs: Knobs
  let width: CGFloat
  let wide: Bool

  private var dotted: Bool { wide && knobs.footEnd == 1 && !foot.dots.isEmpty }
  private var signed: Bool { wide && knobs.footEnd == 2 }

  /// The size its words stand whole at: a little smaller where the row is
  /// narrow, and none at all, rather than half a line, where that is not
  /// enough.
  private var size: CGFloat? {
    let start = MarkView.has(foot.mark) ? knobs.foot + 4.5 : 0
    let end: CGFloat =
      dotted
      ? CGFloat(foot.dots.count) * 13 + 3
      : signed ? AstutType.wide("Astute", in: AstutType.display(knobs.foot + 1.5)) + 8 : 0
    let whole = AstutType.wide(foot.text, in: AstutType.text(knobs.foot))
    let fits = (width - start - end) / max(whole, 1)
    return fits >= 1 ? knobs.foot : fits >= 0.7 ? knobs.foot * fits * 0.99 : nil
  }

  var body: some View {
    let quiet = ink.quiet(0.72, print: knobs.print)
    let size = self.size
    HStack(spacing: 0) {
      if size != nil, MarkView.has(foot.mark) {
        MarkView(name: foot.mark, size: knobs.foot + 2)
          .padding(.leading, -1.5)
          .padding(.trailing, 4)
          .accessibilityHidden(true)
      }
      if let size {
        Text(foot.text)
          .font(AstutType.figtree(size, weight: 600))
          .lineLimit(1)
          .fixedSize()
      }
      Spacer(minLength: 0)
      if dotted {
        HStack(spacing: 5) {
          ForEach(Array(foot.dots.enumerated()), id: \.offset) { _, read in
            ZStack {
              if read { Circle().fill() } else { Circle().strokeBorder(lineWidth: 1.4) }
            }
            .frame(width: 8, height: 8)
          }
        }
        .accessibilityHidden(true)
      } else if signed {
        Text("Astute").font(AstutType.fraunces(knobs.foot + 1.5, weight: 600))
      }
    }
    .foregroundColor(quiet)
    .frame(height: knobs.foot + 3)
  }
}

// MARK: - Today's card

struct CardData {
  var card: WidgetCard
  /// The line at the foot: the streak, the day done, the plain promise, or
  /// that the card is one of Explore's.
  var foot = Foot()
}

enum CardSize { case small, medium, large, rectangular }

/// The next card to read today, as the app draws it; once the five are read,
/// one of Explore's, and the foot says so.
struct CardView: View {
  let data: CardData
  let size: CardSize
  var look = Look.full
  /// The margin the system would give the widget's words.
  var margin: CGFloat = 16
  var knobs = Knobs()

  var body: some View {
    GeometryReader { box in
      CardFace(
        card: data.card, size: box.size, most: CardView.most(size, knobs),
        steps: CardView.steps(size, margin: margin, knobs), foot: data.foot, look: look,
        knobs: knobs, above: size == .rectangular ? 0.5 : 0.33)
    }
  }

  static func most(_ size: CardSize, _ knobs: Knobs) -> CGFloat {
    switch size {
    case .small: return knobs.small
    case .medium: return knobs.medium
    case .large: return knobs.large
    case .rectangular: return knobs.lock
    }
  }

  static func steps(_ size: CardSize, margin: CGFloat, _ knobs: Knobs) -> [Step] {
    let least = knobs.least
    let most = CardView.most(size, knobs)
    if size == .rectangular {
      // Three lines and the subject, or five of the question alone; the
      // lines closer together before a word is lost.
      return [
        Step(edge: 0, least: max(13, least)),
        Step(edge: 0, least: max(13, least), air: 102),
        Step(edge: 0, head: false, least: max(12.5, least)),
        Step(edge: 0, head: false, least: least, air: 100),
      ]
    }
    let near = min(margin, knobs.edge)
    return [
      Step(edge: margin, foot: true, least: max(least, most * 0.7)),
      Step(edge: margin, least: max(least, most * 0.62)),
      Step(edge: near, least: least),
      Step(edge: near, head: false, least: least),
    ]
  }
}

// MARK: - Streak

struct StreakData {
  var streak: Int
  /// "Day streak", in the reader's language.
  var title: String
  /// "12-day streak", for the line over the clock.
  var text: String
  /// What to say while there is no streak.
  var start: String
  /// The last seven days, oldest first.
  var week: [Bool]
  var labels: [String]
}

enum StreakSize { case small, circular, inline }

/// The days in a row, large, and the week under it: seven dots, filled for
/// a day read through, the last one today's.
struct StreakView: View {
  let data: StreakData
  let size: StreakSize
  var look = Look.full
  var margin: CGFloat = 16
  var knobs = Knobs()

  var body: some View {
    switch size {
    case .small: small
    case .circular: circular
    case .inline: inline
    }
  }

  private var ink: Paint { look == .tinted ? .white : .cream }
  private var name: CGFloat { max(knobs.head, 11) }

  private var small: some View {
    GeometryReader { box in
      let width = box.size.width - 2 * margin
      let week = data.week.count == 7
      VStack(alignment: .leading, spacing: 0) {
        Head(
          mark: "streak", name: data.title, size: name,
          color: ink.quiet(0.92, print: knobs.print),
          markColor: look == .tinted ? .white : Paint.flame.color
        )
        .accented()
        if data.streak > 0 {
          Spacer(minLength: 0)
          Text(verbatim: "\(data.streak)")
            .font(AstutType.fraunces(numeral(width)))
            .tracking(-2)
            .foregroundColor(ink.color)
            .fixedSize()
            .frame(height: 50)
            // A numeral's own air at its left, taken off: it stands under
            // the flame and over the first day.
            .padding(.leading, -2)
          Spacer(minLength: 0)
        } else {
          let room = CGSize(
            width: width,
            height: box.size.height - 2 * margin - Head.tall(name) - 8 - (week ? 27 + 8 : 0))
          Words(
            set: Typeset.fit(data.start, in: room, from: knobs.small, to: 11, air: 1.1)
              ?? Typeset.cut(data.start, in: room, size: 11, air: 1.1),
            color: ink.color
          )
          .padding(.top, 8)
          Spacer(minLength: 0)
        }
        if week { days }
      }
      .padding(margin)
      .frame(width: box.size.width, height: box.size.height, alignment: .topLeading)
    }
  }

  /// The size the days in a row are set at: as tall as the card has room
  /// for, and smaller when there are too many of them for its width.
  private func numeral(_ width: CGFloat) -> CGFloat {
    let wide = AstutType.wide("\(data.streak)", in: AstutType.display(62))
    return min(62, 62 * width / max(wide, 1))
  }

  private var days: some View {
    HStack(spacing: 0) {
      ForEach(0..<7, id: \.self) { i in
        let done = data.week[i]
        let today = i == 6
        if i > 0 { Spacer(minLength: 0) }
        VStack(spacing: 4) {
          ZStack {
            Circle().fill(ink.color.opacity(done ? 1 : 0))
            Circle().strokeBorder(
              ink.color.opacity(done ? 0 : (today ? 0.92 : 0.4)), lineWidth: today ? 1.7 : 1.4)
          }
          .frame(width: 10, height: 10)
          Text(i < data.labels.count ? data.labels[i] : "")
            .font(AstutType.figtree(10.5, weight: 600))
            .foregroundColor(ink.color.opacity(today ? 0.95 : 0.62))
            .fixedSize()
            .frame(height: 13)
        }
        .frame(width: 11)
      }
    }
    .accessibilityHidden(true)
  }

  /// A ring for the week, and the days in a row inside it.
  private var circular: some View {
    let doneThisWeek = data.week.filter { $0 }.count
    // In the lock screen's own tint: the track a shade of it, the week in
    // full.
    return ZStack {
      Circle().stroke(.tertiary, lineWidth: 4.5)
      Circle()
        .trim(from: 0, to: CGFloat(doneThisWeek) / 7)
        .stroke(.primary, style: StrokeStyle(lineWidth: 4.5, lineCap: .round))
        .rotationEffect(.degrees(-90))
      VStack(spacing: 0) {
        MarkView(name: "streak", size: 13)
        Text(verbatim: "\(data.streak)")
          .font(AstutType.fraunces(data.streak > 999 ? 13 : data.streak > 99 ? 17 : 21))
          .fixedSize()
          .frame(height: 19)
      }
      .padding(.bottom, 3)
    }
    .padding(3)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(Text(data.streak > 0 ? data.text : data.title))
  }

  /// The line over the clock, in the phone's own face, with the flame.
  private var inline: some View {
    Label(data.streak > 0 ? data.text : "Astute", systemImage: "flame.fill")
  }
}

// MARK: - Today's five

struct FiveData {
  /// "Today's five", in the reader's language.
  var title: String
  var cards: [WidgetCard]
  /// How far the day has got, said in full and in short: "2 of 5 read" and
  /// "2/5". The row takes the longest it has the room for.
  var ends: [String]
  /// What to say while there are no cards to show.
  var empty = ""
}

/// How a card still to read, or read, stands among the others.
private struct TileDress {
  let fill: Color
  let ring: Color
  let ink: Paint

  init(_ card: WidgetCard, _ look: Look, _ knobs: Knobs) {
    if look == .tinted {
      // A tint keeps only how opaque a thing is: solid colours would be one
      // white block each.
      fill = .white.opacity(card.read ? 0.3 : 0.08)
      ring = .white.opacity(card.read ? 0 : 0.5)
      ink = .white
    } else {
      fill = card.read ? card.color.color : card.color.color.opacity(Double(knobs.waiting) / 100)
      ring = card.color.color.opacity(card.read ? 0 : 0.8)
      ink = card.read ? card.ink : .cream
    }
  }
}

/// The day's five in their colours, in the order they are read: a card read
/// is solid with a tick, one still to read is its colour, faint, with a ring.
/// Medium, five small cards side by side, each with its subject's mark;
/// large, one above the other, each with its question whole. Every card
/// opens itself.
struct FiveView: View {
  let data: FiveData
  var large = false
  var look = Look.full
  var margin: CGFloat = 16
  var knobs = Knobs()

  private var ink: Paint { look == .tinted ? .white : .cream }
  private var name: CGFloat { max(knobs.head, 11) }

  var body: some View {
    GeometryReader { box in
      if data.cards.isEmpty {
        message(box.size)
      } else if large {
        rows(box.size)
      } else {
        tiles(box.size)
      }
    }
  }

  private func head(_ width: CGFloat, ended: Bool = true) -> some View {
    Head(
      mark: "today", name: data.title, size: name,
      color: ink.quiet(0.92, print: knobs.print),
      ends: ended ? data.ends : [], endColor: ink.quiet(0.72, print: 72), width: width)
  }

  private func message(_ size: CGSize) -> some View {
    let room = CGSize(
      width: size.width - 2 * margin, height: size.height - 2 * margin - Head.tall(name) - 10)
    return VStack(alignment: .leading, spacing: 10) {
      head(room.width, ended: false)
      Words(
        set: Typeset.fit(data.empty, in: room, from: knobs.medium, to: 12, air: 1.12)
          ?? Typeset.cut(data.empty, in: room, size: 12, air: 1.12),
        color: ink.color)
    }
    .padding(margin)
    .frame(width: size.width, height: size.height, alignment: .topLeading)
  }

  // Side by side.

  private func tiles(_ size: CGSize) -> some View {
    VStack(alignment: .leading, spacing: 11) {
      head(size.width - 2 * margin)
      HStack(spacing: 7) {
        ForEach(Array(data.cards.enumerated()), id: \.offset) { _, card in
          CardLink(url: card.link) { tile(card) }
        }
      }
      .frame(maxHeight: .infinity)
    }
    .padding(margin)
    .frame(width: size.width, height: size.height, alignment: .topLeading)
  }

  private func ground(_ dress: TileDress, _ corner: CGFloat) -> some View {
    ZStack {
      RoundedRectangle(cornerRadius: corner, style: .continuous).fill(dress.fill)
      RoundedRectangle(cornerRadius: corner, style: .continuous)
        .strokeBorder(dress.ring, lineWidth: 1.6)
    }
    .accented()
  }

  private func tile(_ card: WidgetCard) -> some View {
    let dress = TileDress(card, look, knobs)
    return ZStack {
      ground(dress, 14)
      MarkView(name: card.subject, size: 25)
        .foregroundColor(dress.ink.color)
        .padding(.bottom, card.read ? 16 : 0)
      if card.read {
        MarkView(name: "check", size: 15)
          .foregroundColor(dress.ink.color)
          .frame(maxHeight: .infinity, alignment: .bottom)
          .padding(.bottom, 10)
      }
    }
    .contentShape(Rectangle())
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(Text(card.topic))
  }

  // One above the other.

  private func rows(_ size: CGSize) -> some View {
    let plan = RowsPlan.of(data.cards, in: size, margin: margin, head: name, knobs: knobs)
    return VStack(alignment: .leading, spacing: 0) {
      if plan.step.head {
        head(size.width - 2 * plan.step.edge)
          .padding(.bottom, plan.step.under)
      }
      VStack(spacing: plan.step.gap) {
        ForEach(Array(data.cards.enumerated()), id: \.offset) { i, card in
          CardLink(url: card.link) { row(card, plan.rows[i], plan.step) }
        }
      }
    }
    .padding(plan.step.edge)
    .frame(width: size.width, height: size.height, alignment: .topLeading)
  }

  private func row(_ card: WidgetCard, _ plan: RowsPlan.Row, _ step: RowsPlan.Step) -> some View {
    let dress = TileDress(card, look, knobs)
    return ZStack {
      ground(dress, 14)
      HStack(alignment: .top, spacing: RowsPlan.markGap) {
        MarkView(name: card.subject, size: RowsPlan.mark)
          .foregroundColor(dress.ink.color)
          .frame(width: RowsPlan.mark, height: max(RowsPlan.mark, plan.words?.pitch ?? 0))
        if let words = plan.words {
          Words(set: words, color: dress.ink.color)
            .frame(minHeight: RowsPlan.mark)
        } else {
          Text(card.topic)
            .font(AstutType.figtree(13, weight: 600))
            .foregroundColor(dress.ink.color)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(height: RowsPlan.mark)
          Spacer(minLength: 0)
        }
        if card.read {
          MarkView(name: "check", size: 15)
            .foregroundColor(dress.ink.color)
            .frame(height: max(RowsPlan.mark, plan.words?.pitch ?? 0))
        }
      }
      .padding(.horizontal, step.side)
    }
    .frame(height: plan.tall)
    .contentShape(Rectangle())
  }
}

/// How the five stand one above the other: every question whole, as large as
/// the widget holds the five of them, and a row taller than the others only
/// when its question asks for it.
struct RowsPlan {
  static let mark: CGFloat = 18
  static let markGap: CGFloat = 9

  struct Step {
    var edge: CGFloat
    var head = true
    /// The room under the head, inside a row over and beside its words, and
    /// between one row and the next.
    var under: CGFloat = 10
    var pad: CGFloat = 8
    var side: CGFloat = 12
    var gap: CGFloat = 6
    var least: CGFloat
    /// A card already read gives up its question and keeps its subject.
    var named = false
  }

  struct Row {
    var words: Setting?
    var tall: CGFloat
  }

  let step: Step
  let rows: [Row]

  static func of(
    _ cards: [WidgetCard], in size: CGSize, margin: CGFloat, head: CGFloat, knobs: Knobs
  ) -> RowsPlan {
    let near = min(margin, knobs.edge)
    let steps = [
      Step(edge: margin, least: max(13.5, knobs.least)),
      Step(edge: near, under: 8, pad: 6, side: 10, gap: 5, least: knobs.least),
      Step(edge: near, under: 8, pad: 6, side: 10, gap: 5, least: knobs.least, named: true),
      Step(
        edge: min(near, 9), head: false, pad: 5, side: 9, gap: 4, least: knobs.least, named: true),
    ]
    func room(_ step: Step) -> CGSize {
      CGSize(
        width: size.width - 2 * step.edge,
        height: size.height - 2 * step.edge - (step.head ? Head.tall(head) + step.under : 0)
          - step.gap * CGFloat(max(0, cards.count - 1)))
    }
    func wide(_ card: WidgetCard, _ step: Step) -> CGFloat {
      room(step).width - 2 * step.side - mark - markGap - (card.read ? 15 + markGap : 0)
    }
    for step in steps {
      var at = max(knobs.tile, step.least)
      while true {
        let air = knobs.air / 100
        let all = room(step).height
        var rows: [Row] = []
        for card in cards {
          if step.named && card.read {
            rows.append(Row(words: nil, tall: mark + 2 * step.pad))
            continue
          }
          guard let lines = Typeset.lines(card.question, size: at, width: wide(card, step) - 1)
          else { break }
          let words = Setting(
            text: card.question, lines: lines, size: at, pitch: at * air, whole: true)
          rows.append(Row(words: words, tall: max(mark, words.height) + 2 * step.pad))
        }
        if rows.count == cards.count, rows.reduce(0, { $0 + $1.tall }) <= all + 0.01 {
          return RowsPlan(step: step, rows: shared(rows, all))
        }
        if at <= step.least { break }
        at = max(step.least, at - 0.5)
      }
    }
    // Not even so: each card by its subject, and no question cut short.
    let step = steps[2]
    let rows = cards.map { _ in Row(words: nil, tall: mark + 2 * step.pad) }
    return RowsPlan(step: step, rows: shared(rows, room(step).height))
  }

  /// [rows] as tall as each other as far as they can be: the room over what
  /// they need goes to the shortest first.
  private static func shared(_ rows: [Row], _ all: CGFloat) -> [Row] {
    var level = all / CGFloat(max(1, rows.count))
    // The rows taller than the level keep their height, and the others share
    // what is left; a few rounds settle it, there being five.
    for _ in 0..<rows.count {
      let over = rows.filter { $0.tall > level }
      let under = rows.count - over.count
      if under == 0 { break }
      level = (all - over.reduce(0) { $0 + $1.tall }) / CGFloat(under)
    }
    return rows.map { Row(words: $0.words, tall: max($0.tall, level)) }
  }
}

// MARK: - Explore

struct ExploreData {
  /// The day's cards, all of them; each turn of the day shows its share.
  var cards: [WidgetCard]
  /// Which turn of the day this is, so the cards move on.
  var turn = 0
  /// What to say while there are no cards to show.
  var title: String
  var empty: String
}

/// Cards from Explore, chosen for the day: two on the medium widget, four on
/// the large, each the app's card, edge to edge. Every card opens itself.
struct ExploreView: View {
  let data: ExploreData
  var large = false
  var look = Look.full
  var margin: CGFloat = 16
  var knobs = Knobs()

  private static let gap: CGFloat = 8
  private var ink: Paint { look == .tinted ? .white : .cream }

  var body: some View {
    GeometryReader { box in
      if data.cards.isEmpty {
        message(box.size)
      } else {
        grid(box.size)
      }
    }
  }

  private func message(_ size: CGSize) -> some View {
    let name = max(knobs.head, 11)
    let room = CGSize(
      width: size.width - 2 * margin, height: size.height - 2 * margin - Head.tall(name) - 10)
    return VStack(alignment: .leading, spacing: 10) {
      Head(
        mark: "explore", name: data.title, size: name,
        color: ink.quiet(0.92, print: knobs.print))
      Words(
        set: Typeset.fit(data.empty, in: room, from: knobs.medium, to: 12, air: 1.12)
          ?? Typeset.cut(data.empty, in: room, size: 12, air: 1.12),
        color: ink.color)
    }
    .padding(margin)
    .frame(width: size.width, height: size.height, alignment: .topLeading)
  }

  private func grid(_ size: CGSize) -> some View {
    let edge = min(margin, ExploreView.gap)
    let down = large ? 2 : 1
    let cell = CGSize(
      width: (size.width - 2 * edge - ExploreView.gap) / 2,
      height: (size.height - 2 * edge - ExploreView.gap * CGFloat(down - 1)) / CGFloat(down))
    let shown = ExploreView.pick(
      data.cards, turn: data.turn, count: down * 2, cell: cell, knobs: knobs)
    return VStack(spacing: ExploreView.gap) {
      ForEach(0..<down, id: \.self) { r in
        HStack(spacing: ExploreView.gap) {
          ForEach(0..<2, id: \.self) { c in
            let i = r * 2 + c
            if i < shown.count {
              CardLink(url: shown[i].link) { face(shown[i], cell) }
            } else {
              Color.clear.frame(width: cell.width, height: cell.height)
            }
          }
        }
      }
    }
    .padding(edge)
    .frame(width: size.width, height: size.height, alignment: .topLeading)
  }

  private func face(_ card: WidgetCard, _ cell: CGSize) -> some View {
    let dress = Dress(card, look, knobs)
    let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
    return CardFace(
      card: card, size: cell, most: knobs.tile, steps: ExploreView.steps(knobs),
      look: look, knobs: knobs
    )
    .background(shape.fill(dress.ground?.color ?? .white.opacity(0.16)))
    .overlay(shape.strokeBorder(dress.ring?.color ?? .clear, lineWidth: 2))
    .contentShape(Rectangle())
  }

  static func steps(_ knobs: Knobs) -> [Step] {
    [
      Step(edge: 12, least: max(knobs.least, knobs.tile * 0.75)),
      Step(edge: 10, least: knobs.least),
      Step(edge: 10, head: false, least: knobs.least),
    ]
  }

  /// [count] of [cards] for the [turn]th turn of the day, going round them:
  /// of those whose questions stand whole with their subjects on a card this
  /// size, for as long as there are enough. The day has eight, so a long one
  /// gives way to another here and is met in the app.
  static func pick(
    _ cards: [WidgetCard], turn: Int, count: Int, cell: CGSize, knobs: Knobs
  ) -> [WidgetCard] {
    let steps = Array(ExploreView.steps(knobs).prefix(2))
    let fitting = cards.filter {
      Plan.of($0.question, in: cell, most: knobs.tile, steps: steps, knobs: knobs).words.whole
    }
    let from =
      fitting.count >= count ? fitting : cards.sorted { $0.question.count < $1.question.count }
    guard !from.isEmpty, count > 0 else { return [] }
    let n = min(count, from.count)
    let start = fitting.count >= count ? (turn * n) % from.count : 0
    return (0..<n).map { from[(start + $0) % from.count] }
  }
}
