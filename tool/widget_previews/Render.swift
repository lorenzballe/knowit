// Draws the home-screen and lock-screen widgets to pictures, from the very
// code the iPhone draws them with (ios/AstutWidget/) and from what the app
// really hands them (samples.json, written by tool/widget_samples.dart), so
// that they can be seen and checked without a phone:
//
//   render <fonts> <samples.json> <out> [questions.txt]
//
// With the bank's questions, one to a line, it also says how large each
// would be set on every widget of every phone, and how many would be cut: of
// one question in twelve, or of as many as EVERY says (1, all of them, takes
// ten minutes).
//
// It is compiled for iOS and run on a Mac: draw.sh, which
// .github/workflows/widget-previews.yml runs on every change to the widgets
// on main, and the `widgets` job of ios-check.yml on any branch. What only
// the phone can show, the tint of a tinted Home Screen and StandBy's own
// light, is stood in for here by the looks the widgets take there.

import CoreText
import ImageIO
import SwiftUI
import UniformTypeIdentifiers
import WidgetKit

// MARK: - Phones

/// The sizes the widgets have on a phone, in points.
struct Phone {
  let name: String
  let small: CGSize
  let medium: CGSize
  let large: CGSize
  let rectangle: CGSize
  let circle: CGFloat

  init(_ name: String, _ s: CGFloat, _ w: CGFloat, _ l: CGFloat, _ r: (CGFloat, CGFloat)) {
    self.name = name
    small = CGSize(width: s, height: s)
    medium = CGSize(width: w, height: s)
    large = CGSize(width: w, height: l)
    rectangle = CGSize(width: r.0, height: r.1)
    circle = r.1
  }

  static let usual = Phone("393", 158, 338, 354, (160, 72))
  static let all = [
    Phone("320", 141, 292, 311, (153, 68)),
    Phone("375 SE", 148, 321, 324, (153, 68)),
    Phone("375", 155, 329, 345, (157, 72)),
    usual,
    Phone("414 Plus", 159, 348, 357, (170, 76)),
    Phone("414", 169, 360, 379, (160, 72)),
    Phone("430", 170, 364, 382, (172, 76)),
    Phone("iPad mini", 141, 305.5, 305.5, (160, 72)),
    Phone("iPad", 155, 342, 342, (160, 72)),
    Phone("iPad 13", 170, 378.5, 378.5, (172, 76)),
  ]
}

// MARK: - Readers

/// What the app handed over for a reader, and when their widgets are looked
/// at: [later] days after, at [hour].
struct Reader {
  let snap: Snapshot
  let now: Date

  init(_ sample: [String: Any], later: Int = 0, hour: Int = 10) {
    snap = Snapshot { sample[$0] }!
    let day = Shared.midnight(later, after: Shared.dayKey.date(from: snap.date)!)
    now = Calendar.current.date(byAdding: .hour, value: hour, to: day)!
  }

  var card: CardEntry {
    CardProvider.entries(snap, from: now).first
      ?? CardEntry(date: now, data: CardProvider.resting)
  }
  var streak: StreakEntry { StreakProvider.entries(snap, from: now)[0] }
  var five: FiveEntry { FiveProvider.entries(snap, from: now)[0] }
  var explore: ExploreEntry {
    ExploreProvider.entries(snap, from: now).first
      ?? ExploreEntry(date: now, data: ExploreProvider.data([], turn: 0))
  }
}

// MARK: - A widget as the phone frames it

struct Placed<Content: View, Ground: View>: View {
  let size: CGSize
  var look = Look.full
  @ViewBuilder let ground: () -> Ground
  @ViewBuilder let content: () -> Content

  var body: some View {
    let shape = RoundedRectangle(cornerRadius: 23, style: .continuous)
    content()
      .frame(width: size.width, height: size.height)
      .background {
        switch look {
        case .full: ground()
        case .tinted: Color.black.opacity(0.45)
        case .bare: Color.black
        }
      }
      .containerShape(shape)
      .clipShape(shape)
  }
}

struct CardTile: View {
  let entry: CardEntry
  let size: CardSize
  let box: CGSize
  var look = Look.full

  var body: some View {
    Placed(size: box, look: look, ground: { CardGround(card: entry.data.card) }) {
      CardView(data: entry.data, size: size, look: look, margin: 16, knobs: entry.knobs)
    }
  }
}

struct StreakTile: View {
  let entry: StreakEntry
  let box: CGSize
  var look = Look.full

  var body: some View {
    Placed(size: box, look: look, ground: { AstutLights() }) {
      StreakView(data: entry.data, size: .small, look: look, margin: 16, knobs: entry.knobs)
    }
  }
}

struct FiveTile: View {
  let entry: FiveEntry
  let box: CGSize
  var look = Look.full

  var body: some View {
    Placed(size: box, look: look, ground: { Paint.night.color }) {
      FiveView(
        data: entry.data, large: box.height > 200, look: look, margin: 16, knobs: entry.knobs)
    }
  }
}

struct ExploreTile: View {
  let entry: ExploreEntry
  let box: CGSize
  var look = Look.full

  var body: some View {
    Placed(size: box, look: look, ground: { Paint.night.color }) {
      ExploreView(
        data: entry.data, large: box.height > 200, look: look, margin: 16, knobs: entry.knobs)
    }
  }
}

// MARK: - Sheets

/// A Home Screen's picture behind the widgets, by day or by night.
struct Wallpaper: View {
  let dark: Bool

  var body: some View {
    LinearGradient(
      colors: dark
        ? [Color(red: 0.10, green: 0.12, blue: 0.20), Color(red: 0.03, green: 0.03, blue: 0.06)]
        : [Color(red: 0.72, green: 0.80, blue: 0.90), Color(red: 0.93, green: 0.88, blue: 0.84)],
      startPoint: .topLeading, endPoint: .bottomTrailing)
  }
}

/// Every home-screen widget of one reader, on one phone.
struct HomeSheet: View {
  let reader: Reader
  let phone: Phone
  let dark: Bool
  var look = Look.full

  var body: some View {
    let gap: CGFloat = 22
    HStack(alignment: .top, spacing: 30) {
      VStack(alignment: .leading, spacing: gap) {
        HStack(spacing: phone.medium.width - 2 * phone.small.width) {
          CardTile(entry: reader.card, size: .small, box: phone.small, look: look)
          StreakTile(entry: reader.streak, box: phone.small, look: look)
        }
        CardTile(entry: reader.card, size: .medium, box: phone.medium, look: look)
        CardTile(entry: reader.card, size: .large, box: phone.large, look: look)
      }
      VStack(alignment: .leading, spacing: gap) {
        FiveTile(entry: reader.five, box: phone.medium, look: look)
        FiveTile(entry: reader.five, box: phone.large, look: look)
        ExploreTile(entry: reader.explore, box: phone.medium, look: look)
      }
      VStack(alignment: .leading, spacing: gap) {
        ExploreTile(entry: reader.explore, box: phone.large, look: look)
        LockScreen(reader: reader, phone: phone)
      }
    }
    .padding(36)
    .background(Wallpaper(dark: dark))
  }
}

/// The top of a Lock Screen: the line over the clock, and the row under it.
struct LockScreen: View {
  let reader: Reader
  let phone: Phone
  var day = "Tue 29"
  var corner: CGFloat = 30

  var body: some View {
    VStack(spacing: 6) {
      HStack(spacing: 6) {
        Text(verbatim: day)
        StreakView(data: reader.streak.data, size: .inline)
      }
      .font(.system(size: 16, weight: .semibold))
      Text("9:41").font(.system(size: 76, weight: .semibold, design: .rounded))
      HStack(spacing: 12) {
        CardView(
          data: reader.card.data, size: .rectangular, look: .tinted, margin: 0,
          knobs: reader.card.knobs
        )
        .frame(width: phone.rectangle.width, height: phone.rectangle.height)
        StreakView(data: reader.streak.data, size: .circular, look: .tinted)
          .frame(width: phone.circle, height: phone.circle)
          .background(Circle().fill(.white.opacity(0.16)))
      }
    }
    .foregroundColor(.white)
    .environment(\.colorScheme, .dark)
    .padding(.vertical, 18)
    .frame(width: phone.medium.width)
    .background(
      RoundedRectangle(cornerRadius: corner).fill(
        LinearGradient(
          colors: [Color(red: 0.16, green: 0.20, blue: 0.34), .black], startPoint: .top,
          endPoint: .bottom)))
  }
}

/// The site's Home Screen (site/assets/widgets-home.webp): one card, the
/// streak, the five of the day and two of Explore, each of them whole.
struct SiteHome: View {
  let reader: Reader
  let phone: Phone

  var body: some View {
    VStack(alignment: .leading, spacing: 20) {
      HStack(spacing: phone.medium.width - 2 * phone.small.width) {
        CardTile(entry: reader.card, size: .small, box: phone.small)
        StreakTile(entry: reader.streak, box: phone.small)
      }
      FiveTile(entry: reader.five, box: phone.medium)
      ExploreTile(entry: reader.explore, box: phone.medium)
    }
    .padding(26)
    .frame(width: 390, height: 650, alignment: .top)
    .background(
      LinearGradient(
        colors: [Color(red: 0.17, green: 0.19, blue: 0.36), Color(red: 0.27, green: 0.16, blue: 0.33)],
        startPoint: .topLeading, endPoint: .bottomTrailing))
  }
}

/// StandBy: two small widgets side by side on black, twice their size.
struct StandBy: View {
  let reader: Reader
  let phone: Phone

  var body: some View {
    HStack(spacing: 26) {
      CardTile(entry: reader.card, size: .small, box: phone.small, look: .bare)
      StreakTile(entry: reader.streak, box: phone.small, look: .bare)
    }
    .padding(20)
    .background(Color.black)
  }
}

/// A row for each of some days after the app was last opened.
struct AwaySheet: View {
  let sample: [String: Any]
  let days: [Int]
  let phone: Phone

  var body: some View {
    VStack(alignment: .leading, spacing: 20) {
      ForEach(days, id: \.self) { day in
        let reader = Reader(sample, later: day, hour: day == 0 ? 10 : 8)
        VStack(alignment: .leading, spacing: 6) {
          Text(verbatim: "+\(day)").font(.system(size: 13, weight: .bold)).foregroundColor(.white)
          HStack(spacing: 20) {
            CardTile(entry: reader.card, size: .small, box: phone.small)
            StreakTile(entry: reader.streak, box: phone.small)
            FiveTile(entry: reader.five, box: phone.medium)
            ExploreTile(entry: reader.explore, box: phone.medium)
          }
        }
      }
    }
    .padding(30)
    .background(Wallpaper(dark: true))
  }
}

/// What the widgets say before the app has spoken to them: on a screen, and
/// in the gallery.
struct UnknownSheet: View {
  let phone: Phone

  var body: some View {
    let now = Date()
    let nothing = ExploreEntry(date: now, data: ExploreProvider.data([], turn: 0))
    let some = ExploreEntry(date: now, data: ExploreProvider.data(ExploreProvider.sample, turn: 0))
    let resting = CardEntry(date: now, data: CardProvider.resting)
    let sample = CardEntry(date: now, data: CardProvider.sample)
    VStack(alignment: .leading, spacing: 20) {
      HStack(spacing: 20) {
        CardTile(entry: resting, size: .small, box: phone.small)
        StreakTile(entry: StreakProvider.asking(from: now), box: phone.small)
        FiveTile(entry: FiveProvider.asking(from: now), box: phone.medium)
        ExploreTile(entry: nothing, box: phone.medium)
      }
      HStack(spacing: 20) {
        CardTile(entry: sample, size: .small, box: phone.small)
        StreakTile(entry: StreakEntry(date: now, data: StreakProvider.sample), box: phone.small)
        FiveTile(entry: FiveEntry(date: now, data: FiveProvider.sample), box: phone.medium)
        ExploreTile(entry: some, box: phone.medium)
      }
    }
    .padding(30)
    .background(Wallpaper(dark: false))
  }
}

/// Every subject's mark and the icons, as the widgets draw them.
struct MarksSheet: View {
  var body: some View {
    let names = AstutMarks.lines.keys.sorted() + AstutMarks.solids.keys.sorted()
    LazyVGrid(columns: Array(repeating: GridItem(.fixed(92)), count: 7), spacing: 16) {
      ForEach(names, id: \.self) { name in
        VStack(spacing: 6) {
          MarkView(name: name, size: 48)
          Text(verbatim: name).font(AstutType.figtree(11))
        }
      }
    }
    .foregroundColor(Paint.cream.color)
    .padding(24)
    .frame(width: 760)
    .background(Paint.night.color)
  }
}

/// One card at every size of phone.
struct SizesSheet: View {
  let reader: Reader

  var body: some View {
    VStack(alignment: .leading, spacing: 18) {
      ForEach(Array(Phone.all.enumerated()), id: \.offset) { _, phone in
        VStack(alignment: .leading, spacing: 5) {
          Text(verbatim: phone.name).font(.system(size: 12, weight: .bold))
          HStack(alignment: .top, spacing: 18) {
            CardTile(entry: reader.card, size: .small, box: phone.small)
            CardTile(entry: reader.card, size: .medium, box: phone.medium)
            ExploreTile(entry: reader.explore, box: phone.medium)
            FiveTile(entry: reader.five, box: phone.large)
          }
        }
      }
    }
    .padding(30)
    .background(Wallpaper(dark: false))
  }
}

// MARK: - The bank against every size

/// How every question of the bank would stand: how many are cut, how many
/// lose the subject over them, and how large they are set.
enum Census {
  static func say(_ questions: [String]) {
    let knobs = Knobs()
    func line(_ name: String, _ plans: [Plan]) {
      let cut = plans.filter { !$0.words.whole }.count
      let bare = plans.filter { !$0.step.head }.count
      let sizes = plans.map { $0.words.size }.sorted()
      func at(_ p: Double) -> String {
        String(format: "%.1f", sizes[Int(Double(sizes.count - 1) * p)])
      }
      func share(_ n: Int) -> String {
        String(format: "%.2f%%", Double(n) * 100 / Double(plans.count))
      }
      print(
        "\(name): cut \(share(cut)), no head \(share(bare)), size p1 \(at(0.01)) p10 \(at(0.1))"
          + " p50 \(at(0.5)) p90 \(at(0.9))")
    }
    for phone in Phone.all {
      print("== \(phone.name)")
      for (name, size, box, margin) in [
        ("small", CardSize.small, phone.small, CGFloat(16)),
        ("medium", .medium, phone.medium, 16),
        ("large", .large, phone.large, 16),
        ("lock", .rectangular, phone.rectangle, 0),
      ] {
        line(
          name,
          questions.map {
            Plan.of(
              $0, in: box, most: CardView.most(size, knobs),
              steps: CardView.steps(size, margin: margin, knobs), knobs: knobs)
          })
      }
      // The day's eight cards of Explore, by the hundred, and the five.
      var short = 0
      var days = 0
      var without = 0
      var named = 0
      let cell = CGSize(
        width: (phone.medium.width - 24) / 2, height: phone.medium.height - 16)
      for start in stride(from: 0, to: questions.count - 8, by: 23) {
        days += 1
        let cards = (0..<8).map { i -> WidgetCard in
          var card = WidgetCard()
          card.question = questions[(start + i * 131) % questions.count]
          card.topic = "Subject"
          card.subject = "Space"
          card.read = i < 2
          return card
        }
        let steps = ExploreView.steps(knobs)
        let fitting = cards.filter {
          let plan = Plan.of($0.question, in: cell, most: knobs.tile, steps: steps, knobs: knobs)
          return plan.words.whole && plan.step.head
        }
        if fitting.count < 2 { short += 1 }
        let rows = RowsPlan.of(
          Array(cards.prefix(5)), in: phone.large, margin: 16, head: knobs.head, knobs: knobs)
        if rows.rows.allSatisfy({ $0.words == nil }) { without += 1 }
        if rows.step.named { named += 1 }
      }
      print(
        "explore: days with fewer than two whole \(short) of \(days);"
          + " five: days without the questions \(without), days with the read ones named \(named) of \(days)")
    }
  }
}

// MARK: - Drawing

@main
struct Render {
  @MainActor
  static func main() {
    // Said line by line, so that what was drawn before a fall is known.
    setvbuf(stdout, nil, _IOLBF, 0)
    let args = CommandLine.arguments
    guard args.count >= 4 else {
      print("render <fonts> <samples.json> <out> [questions.txt]")
      exit(2)
    }
    let out = URL(fileURLWithPath: args[3])
    try? FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
    for font in ["Fraunces.ttf", "Figtree.ttf"] {
      var error: Unmanaged<CFError>?
      let url = URL(fileURLWithPath: args[1]).appendingPathComponent(font)
      if !CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error) {
        print("font not registered: \(font) \(String(describing: error))")
      }
    }
    print(
      "faces:", CTFontCopyPostScriptName(AstutType.display(20)),
      CTFontCopyPostScriptName(AstutType.text(13)))
    guard let data = FileManager.default.contents(atPath: args[2]),
      let samples = try? JSONSerialization.jsonObject(with: data) as? [String: [String: Any]]
    else {
      print("no samples in \(args[2])")
      exit(1)
    }

    if args.count > 4, let text = try? String(contentsOfFile: args[4], encoding: .utf8) {
      let every = max(1, Int(ProcessInfo.processInfo.environment["EVERY"] ?? "") ?? 12)
      let questions = text.split(separator: "\n").map(String.init).enumerated()
        .filter { $0.offset % every == 0 }.map { $0.element }
      let measured = Date()
      Census.say(questions)
      print(
        String(
          format: "%d questions measured in %.1f s", questions.count,
          Date().timeIntervalSince(measured)))
    }

    var failed = 0
    // Drawn through Core Graphics and not as the renderer's own picture,
    // which asks for a graphics card the Macs these run on may not have.
    func draw<V: View>(_ name: String, scale: CGFloat = 2, _ view: V) {
      let renderer = ImageRenderer(content: view)
      let url = out.appendingPathComponent("\(name).png")
      var picture: CGImage?
      renderer.render(rasterizationScale: scale) { size, draw in
        guard
          let page = CGContext(
            data: nil, width: Int((size.width * scale).rounded(.up)),
            height: Int((size.height * scale).rounded(.up)), bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { return }
        page.scaleBy(x: scale, y: scale)
        draw(page)
        picture = page.makeImage()
      }
      guard let image = picture,
        let file = CGImageDestinationCreateWithURL(
          url as CFURL, UTType.png.identifier as CFString, 1, nil)
      else {
        print("not drawn: \(name)")
        failed += 1
        return
      }
      CGImageDestinationAddImage(file, image, nil)
      CGImageDestinationFinalize(file)
      print("drawn: \(name) \(image.width)x\(image.height)")
    }

    let started = Date()
    for (i, name) in samples.keys.sorted().enumerated() {
      let reader = Reader(samples[name]!)
      draw("home-\(name)", HomeSheet(reader: reader, phone: .usual, dark: i % 2 == 0))
    }
    if let two = samples["en-two"], let done = samples["en-done"], let long = samples["en-long"] {
      draw("tinted", HomeSheet(reader: Reader(two), phone: .usual, dark: false, look: .tinted))
      draw(
        "standby", scale: 4,
        VStack(spacing: 0) {
          StandBy(reader: Reader(two), phone: .usual)
          StandBy(reader: Reader(done), phone: .usual)
          StandBy(reader: Reader(long), phone: .usual)
        })
      draw("away", AwaySheet(sample: two, days: [0, 1, 2, 3, 9], phone: .usual))
      draw("away-done", AwaySheet(sample: done, days: [0, 1, 2, 3], phone: .usual))
      draw("sizes-two", SizesSheet(reader: Reader(two)))
      draw("sizes-long", SizesSheet(reader: Reader(long)))
      draw(
        "home-small-phone",
        HomeSheet(reader: Reader(long), phone: Phone.all[1], dark: true))
    }
    draw("unknown", UnknownSheet(phone: .usual))
    // The site's, in its two languages, of the reader the gallery shows.
    let shown = URL(fileURLWithPath: args[2]).deletingLastPathComponent()
      .appendingPathComponent("gallery.json")
    if let data = FileManager.default.contents(atPath: shown.path),
      let gallery = try? JSONSerialization.jsonObject(with: data) as? [String: [String: Any]]
    {
      for language in ["en", "it"] {
        guard let sample = gallery[language] else { continue }
        let reader = Reader(sample)
        let said = DateFormatter()
        said.locale = Locale(identifier: language)
        said.dateFormat = "EEE d"
        let day = said.string(from: reader.now).capitalized
        draw("site-home-\(language)", scale: 3, SiteHome(reader: reader, phone: .usual))
        draw(
          "site-lock-\(language)", scale: 3,
          LockScreen(reader: reader, phone: .usual, day: day, corner: 0)
            .frame(width: 338, height: 210))
      }
    }
    draw("marks", MarksSheet())
    print(String(format: "drawn in %.1f s, %d failed", Date().timeIntervalSince(started), failed))
    exit(failed == 0 ? 0 : 1)
  }
}
