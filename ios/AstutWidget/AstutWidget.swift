import SwiftUI
import WidgetKit

// Four widgets from one extension: today's card, the streak, today's five
// and Explore. The drawing is in AstutWidgetViews.swift; this is where the
// data comes from, when each widget turns over, and where a tap goes.
//
// Every widget is cards, and every card on one opens that very card: a card
// of today's five opens on Today, one of Explore's in Explore. The link
// names the widget, the card and where the card lives —
// astute://widget?from=card.systemSmall&card=<id>&in=today — and the app
// lands on it.
//
// The app writes everything down in the shared App Group each time it
// runs: today's next card, today's five and the five of each of the next
// fourteen mornings, the streak and the week, the day's cards from Explore
// and the next fortnight's, every line already in the reader's language,
// and the widgets' own numbers, which the server can move (`widget.*`).
// Until that group exists on the Apple account the extension cannot read
// any of it, so today's card and Explore fall back on the day's cards as
// the site publishes them — the same for everybody — and the other two say
// where their data will come from.

// MARK: - What the app wrote down

enum Shared {
  static let group = "group.com.astuto.app"

  static let dayKey: DateFormatter = {
    let f = DateFormatter()
    f.dateFormat = "yyyy-MM-dd"
    f.locale = Locale(identifier: "en_US_POSIX")
    f.calendar = Calendar(identifier: .gregorian)
    return f
  }()

  static func key(_ date: Date) -> String { dayKey.string(from: date) }

  static func days(from: String, to: Date) -> Int {
    guard let start = dayKey.date(from: from) else { return 0 }
    let calendar = Calendar.current
    return calendar.dateComponents(
      [.day], from: calendar.startOfDay(for: start), to: calendar.startOfDay(for: to)
    ).day ?? 0
  }

  /// The start of the day [days] after [date]'s own.
  static func midnight(_ days: Int, after date: Date) -> Date {
    let calendar = Calendar.current
    let start = calendar.startOfDay(for: date)
    return calendar.date(byAdding: .day, value: days, to: start) ?? start
  }

  /// Everything the app handed over, or nil when it never has.
  static func snapshot() -> Snapshot? {
    guard let d = UserDefaults(suiteName: group) else { return nil }
    return Snapshot { d.object(forKey: $0) }
  }
}

/// Where a card lives in the app, as the links say it.
enum CardPlace {
  /// One of today's five, opened on Today.
  static let today = "today"
  /// One of Explore's, opened there.
  static let shelf = "shelf"
}

/// What the app handed over (`AppState.homeWidgetData`), read back.
struct Snapshot {
  /// The day it is about.
  let date: String
  /// The next of that day's five to read, and whether they are all read.
  let card: WidgetCard
  let done: Bool
  let footPlain: String
  let footStreak: String
  let footDone: String
  /// The card each morning ahead opens on.
  let ahead: [String: WidgetCard]
  let streak: Int
  /// The last day the streak still stands on with nothing more read, the
  /// reader's freezes counted; empty from an app that did not say.
  let streakUntil: String
  let streakTitle: String
  let streakText: String
  let streakStart: String
  let week: [Bool]
  let weekLabels: [String]
  let five: [WidgetCard]
  let fiveTitle: String
  let fiveReadText: String
  let fiveDone: String
  let fiveWaiting: String
  let exploreTitle: String
  let exploreFrom: String
  let knobs: Knobs
  /// The five of each morning ahead, and the day's cards from Explore, by
  /// date: each a JSON list, read when its day is drawn.
  private let fives: [String: String]
  private let explore: [String: String]

  /// Read from wherever [value] finds a key. Nil where there is no day in
  /// it: the app has not written yet.
  init?(_ value: (String) -> Any?) {
    func text(_ key: String) -> String { value(key) as? String ?? "" }
    func map(_ key: String) -> [String: String] { value(key) as? [String: String] ?? [:] }
    let day = text("date")
    if day.isEmpty { return nil }
    date = day
    done = (value("done") as? NSNumber)?.boolValue ?? false
    footPlain = text("footPlain")
    footStreak = text("footStreak")
    footDone = text("footDone")
    streak = (value("streak") as? NSNumber)?.intValue ?? 0
    streakUntil = text("streakUntil")
    streakTitle = text("streakTitle")
    streakText = text("streakText")
    streakStart = text("streakStart")
    week = text("weekDone").map { $0 == "1" }
    weekLabels =
      (try? JSONSerialization.jsonObject(with: Data(text("weekLabels").utf8)) as? [String]) ?? []
    five = WidgetCard.list(text("fiveJson"))
    fiveTitle = text("fiveTitle")
    fiveReadText = text("fiveReadText")
    fiveDone = text("fiveDone")
    fiveWaiting = text("fiveWaiting")
    explore = map("shelf")
    exploreTitle = text("shelfTitle")
    exploreFrom = text("shelfFrom")
    knobs = Knobs(json: text("knobs"))

    var dealt = map("fiveAhead")
    if dealt.isEmpty {
      // From the version before the mornings were handed over whole:
      // tomorrow's alone.
      dealt[Shared.key(Shared.midnight(1, after: Shared.dayKey.date(from: day) ?? Date()))] =
        text("fiveTomorrowJson")
    }
    fives = dealt

    // The card, and the one each morning opens on. A name is in the
    // reader's language and `subject` is the bank's own, which finds the
    // mark; a version that handed over one of the two meant the bank's.
    card = WidgetCard([
      "id": text("cardId"), "topic": text("topic"),
      "subject": text("subject").isEmpty ? text("topic") : text("subject"),
      "color": text("color"), "ink": text("ink"), "question": text("question"),
      "hard": value("hard") ?? false,
    ])
    let ids = map("aheadId")
    let topics = map("aheadTopic")
    let subjects = map("aheadSubject")
    let colors = map("aheadColor")
    let inks = map("aheadInk")
    let hard = map("aheadHard")
    var opens: [String: WidgetCard] = [:]
    for (key, question) in map("ahead") where !question.isEmpty {
      opens[key] = WidgetCard([
        "id": ids[key] ?? "", "topic": topics[key] ?? "",
        "subject": subjects[key] ?? topics[key] ?? "",
        "color": colors[key] ?? "", "ink": inks[key] ?? "", "question": question,
        "hard": hard[key] == "1",
      ])
    }
    ahead = opens
  }

  /// The five a morning opens with, dealt by the app before it, none of them
  /// read.
  func five(_ key: String) -> [WidgetCard] { WidgetCard.list(fives[key] ?? "") }

  /// The day's cards from Explore, less the ones the reader has read.
  func explore(_ key: String) -> [WidgetCard] { WidgetCard.list(explore[key] ?? "") }

  /// The streak on [day], [gap] days after this was written: it stands while
  /// the reader's freezes cover the days between, as the app counts it, and
  /// is asked for again after that.
  func streak(on day: Date, gap: Int) -> Int {
    if gap <= 0 { return streak }
    if streakUntil.isEmpty { return gap == 1 && done ? streak : 0 }
    return Shared.key(day) <= streakUntil ? streak : 0
  }
}

extension WidgetCard {
  /// A card as the app and the site write one. [names] are the subjects'
  /// in the reader's language, for a card that only says the bank's.
  init(_ c: [String: Any], names: [String: String] = [:]) {
    self.init()
    let name = c["topic"] as? String ?? ""
    let filed = c["subject"] as? String ?? ""
    id = c["id"] as? String ?? ""
    subject = filed.isEmpty ? name : filed
    topic = names[subject] ?? name
    color = Paint(hex: c["color"] as? String ?? "", fallback: .night)
    ink = Paint(hex: c["ink"] as? String ?? "", fallback: .white)
    question = c["question"] as? String ?? ""
    hard = (c["hard"] as? NSNumber)?.boolValue ?? false
    read = (c["read"] as? NSNumber)?.boolValue ?? false
  }

  static func list(_ json: String) -> [WidgetCard] {
    let list = try? JSONSerialization.jsonObject(with: Data(json.utf8)) as? [[String: Any]]
    return (list ?? []).map { WidgetCard($0) }.filter { !$0.question.isEmpty }
  }
}

// MARK: - The day's cards from the site

/// The day's cards from Explore for the weeks ahead, for a widget the app
/// has not spoken to. Published with every deploy as widget/days.json; every
/// card on it carries its id, so a tap still opens that card, and the
/// subjects' names go with it in every language the app speaks.
enum WebDays {
  static let url = URL(string: "https://astutetheapp.com/widget/days.json")!
  private static let cacheKey = "astut.webDays"

  static func cached() -> [String: [WidgetCard]] {
    parse(UserDefaults.standard.data(forKey: cacheKey))
  }

  static func fetch(_ done: @escaping ([String: [WidgetCard]]) -> Void) {
    let request = URLRequest(
      url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 12)
    URLSession.shared.dataTask(with: request) { data, _, _ in
      let days = WebDays.parse(data)
      if !days.isEmpty {
        UserDefaults.standard.set(data, forKey: WebDays.cacheKey)
        done(days)
      } else {
        done(WebDays.cached())
      }
    }.resume()
  }

  static func parse(_ data: Data?) -> [String: [WidgetCard]] {
    guard let data,
      let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
      let days = root["days"] as? [String: [String: Any]]
    else { return [:] }
    let spoken = String((Bundle.main.preferredLocalizations.first ?? "en").prefix(2))
    let names = (root["topics"] as? [String: [String: String]])?[spoken] ?? [:]
    return days.mapValues { day in
      // A copy kept from before the site carried the day's cards has the
      // question of the day alone.
      (day["shelf"] as? [[String: Any]] ?? [day])
        .map { WidgetCard($0, names: names) }
        .filter { !$0.question.isEmpty }
    }
  }
}

// MARK: - Turning over through the day

struct Turn {
  let at: Date
  /// Which turn of its day, by the clock, so a widget drawn again shows the
  /// cards it was showing.
  let number: Int
}

enum Turns {
  /// How many moments a widget is drawn for at once; when they are over it
  /// is asked again, and goes on from what the app handed over.
  static let most = 48

  /// The moments Explore's cards turn on [day], from [start]: every [hours]
  /// hours by the clock, so a widget showing them is not the same all day.
  static func of(_ day: Date, from start: Date, every hours: Int) -> [Turn] {
    let calendar = Calendar.current
    let every = min(max(hours, 1), 24)
    var out = [Turn(at: start, number: calendar.component(.hour, from: start) / every)]
    for hour in stride(from: every, to: 24, by: every) {
      if let at = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day), at > start {
        out.append(Turn(at: at, number: hour / every))
      }
    }
    return out
  }
}

extension Timeline {
  /// [entries], and when they are over the widget is asked again: past the
  /// last of them, or at midnight for one that stands alone, which nothing
  /// else would end.
  static func turning(_ entries: [EntryType], now: Date) -> Timeline<EntryType> {
    Timeline(
      entries: entries,
      policy: entries.count > 1 ? .atEnd : .after(Shared.midnight(1, after: now)))
  }
}

// MARK: - Today's card

struct CardEntry: TimelineEntry {
  let date: Date
  let data: CardData
  /// Where the card lives in the app, so that a tap opens it there.
  var place: String = CardPlace.today
  var knobs = Knobs()
}

struct CardProvider: TimelineProvider {
  func placeholder(in context: Context) -> CardEntry {
    CardEntry(date: Date(), data: CardProvider.sample)
  }

  func getSnapshot(in context: Context, completion: @escaping (CardEntry) -> Void) {
    let now = Date()
    let first =
      Shared.snapshot().flatMap { CardProvider.entries($0, from: now).first }
      ?? CardProvider.entries(WebDays.cached(), from: now).first
    completion(first ?? placeholder(in: context))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<CardEntry>) -> Void) {
    let now = Date()
    if let snap = Shared.snapshot() {
      let entries = CardProvider.entries(snap, from: now)
      if !entries.isEmpty {
        completion(.turning(entries, now: now))
        return
      }
    }
    WebDays.fetch { days in
      let entries = CardProvider.entries(days, from: now)
      if entries.isEmpty {
        // Nothing yet: offline on first run. Try again in half an hour.
        completion(
          Timeline(
            entries: [CardEntry(date: now, data: CardProvider.resting)],
            policy: .after(now.addingTimeInterval(30 * 60))))
      } else {
        completion(.turning(entries, now: now))
      }
    }
  }

  /// A card for the gallery, on a phone the app has not spoken to yet.
  static let sample = CardData(
    card: FiveProvider.sample.cards.first { !$0.read } ?? FiveProvider.sample.cards[0],
    foot: Foot(text: String(localized: "Five cards a day, two minutes.")))

  /// What a widget with nothing to show yet says.
  static let resting = CardData(
    card: WidgetCard([
      "topic": "Astute", "subject": "today", "color": "#141416", "ink": "#F2F1EC",
      "question": String(localized: "Five cards a day, two minutes."),
    ]))

  /// From the app: today's next card to read, as it wrote it — and once
  /// the five are read, one of Explore's, turning through the day — and
  /// each morning after it the card that morning opens on, from the
  /// calendar it handed over. What was read is only known for the day the
  /// app last saw; a later morning says what the day is, not what it did.
  static func entries(_ snap: Snapshot, from now: Date) -> [CardEntry] {
    let gap = Shared.days(from: snap.date, to: now)
    var out: [CardEntry] = []
    for i in 0...14 {
      let day = Shared.midnight(i, after: now)
      let start = i == 0 ? now : day
      let key = Shared.key(day)
      let sameDay = key == snap.date
      let cards = sameDay && snap.done && snap.knobs.explore ? snap.explore(key) : []
      if !cards.isEmpty {
        out += explore(
          cards, on: day, from: start,
          foot: Foot(text: snap.exploreFrom, mark: "explore", dots: snap.five.map { $0.read }),
          knobs: snap.knobs)
        continue
      }
      guard let card = sameDay ? snap.card : snap.ahead[key], !card.question.isEmpty
      else { continue }
      var foot = Foot(text: snap.footPlain, dots: snap.five(key).map { _ in false })
      let streak = snap.streak(on: day, gap: gap + i)
      if sameDay && snap.done {
        foot = Foot(text: snap.footDone, mark: "check")
      } else if streak > 0 {
        foot.text = snap.footStreak
        foot.mark = "streak"
      }
      if sameDay { foot.dots = snap.five.map { $0.read } }
      out.append(CardEntry(date: start, data: CardData(card: card, foot: foot), knobs: snap.knobs))
    }
    return Array(out.prefix(Turns.most))
  }

  /// From the site: the day's cards from Explore, the same for everybody,
  /// turning through the day. The timeline ends after a week, and the site
  /// is asked again.
  static func entries(_ days: [String: [WidgetCard]], from now: Date) -> [CardEntry] {
    var out: [CardEntry] = []
    for i in 0...7 {
      let day = Shared.midnight(i, after: now)
      guard let cards = days[Shared.key(day)], !cards.isEmpty else { continue }
      out += explore(
        cards, on: day, from: i == 0 ? now : day,
        foot: Foot(text: String(localized: "From Explore"), mark: "explore"), knobs: Knobs())
    }
    return Array(out.prefix(Turns.most))
  }

  /// Explore's cards across the rest of a day, one at a time.
  private static func explore(
    _ cards: [WidgetCard], on day: Date, from start: Date, foot: Foot, knobs: Knobs
  ) -> [CardEntry] {
    Turns.of(day, from: start, every: knobs.hours).map { turn in
      CardEntry(
        date: turn.at, data: CardData(card: cards[turn.number % cards.count], foot: foot),
        place: CardPlace.shelf, knobs: knobs)
    }
  }
}

struct CardWidgetView: View {
  @Environment(\.widgetFamily) private var family
  let entry: CardEntry

  /// Lock-screen families exist from iOS 16, so they are asked about
  /// behind the version check, here, rather than in the view's switch.
  private var size: CardSize {
    if #available(iOS 16.0, *), family == .accessoryRectangular { return .rectangular }
    switch family {
    case .systemMedium: return .medium
    case .systemLarge: return .large
    default: return .small
    }
  }

  /// The card on the widget is the whole widget, so the whole widget opens
  /// it.
  private var link: URL? {
    let id = entry.data.card.id
    return id.isEmpty
      ? AstutLink.from("card", family) : AstutLink.card("card", family, id: id, in: entry.place)
  }

  var body: some View {
    let size = size
    Shown { look, margin in
      CardView(
        data: entry.data, size: size, look: size == .rectangular ? .tinted : look,
        margin: margin, knobs: entry.knobs)
    }
    .astutGround {
      if size == .rectangular {
        Color.clear
      } else {
        CardGround(card: entry.data.card)
      }
    }
    .widgetURL(link)
  }
}

struct TodayCardWidget: Widget {
  // The kind the first version shipped with, so a card already on
  // somebody's home screen stays there.
  let kind = "AstutWidget"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: CardProvider()) { entry in
      CardWidgetView(entry: entry)
    }
    .configurationDisplayName("Today’s card")
    .description("The next of today’s cards, then one from Explore.")
    .supportedFamilies(TodayCardWidget.families)
    .contentMarginsDisabled()
  }

  static var families: [WidgetFamily] {
    if #available(iOS 16.0, *) {
      return [.systemSmall, .systemMedium, .systemLarge, .accessoryRectangular]
    }
    return [.systemSmall, .systemMedium, .systemLarge]
  }
}

// MARK: - Streak

struct StreakEntry: TimelineEntry {
  let date: Date
  let data: StreakData
  var knobs = Knobs()
}

struct StreakProvider: TimelineProvider {
  func placeholder(in context: Context) -> StreakEntry {
    StreakEntry(date: Date(), data: StreakProvider.sample)
  }

  func getSnapshot(in context: Context, completion: @escaping (StreakEntry) -> Void) {
    if let snap = Shared.snapshot() {
      completion(StreakProvider.entries(snap, from: Date())[0])
    } else {
      // In the gallery, what it will look like; on a screen, what is asked.
      completion(
        context.isPreview ? placeholder(in: context) : StreakProvider.asking(from: Date()))
    }
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<StreakEntry>) -> Void) {
    let now = Date()
    completion(
      .turning(
        Shared.snapshot().map { StreakProvider.entries($0, from: now) }
          ?? [StreakProvider.asking(from: now)],
        now: now))
  }

  static let sample = StreakData(
    streak: 12, title: String(localized: "Day streak"), text: "", start: "",
    week: [true, true, true, false, true, true, true],
    labels: ["M", "T", "W", "T", "F", "S", "S"])

  static func asking(from now: Date) -> StreakEntry {
    StreakEntry(
      date: now,
      data: StreakData(
        streak: 0, title: String(localized: "Day streak"), text: "",
        start: String(localized: "Open Astute to see your streak here."), week: [], labels: []))
  }

  /// Today, and each midnight of the week after it, so the days roll on by
  /// themselves. A streak survives a day that has not been read yet, and
  /// the days the reader's freezes cover; past those it cannot be vouched
  /// for, and the widget asks for today's five instead.
  static func entries(_ snap: Snapshot, from now: Date) -> [StreakEntry] {
    (0...7).map { i in
      let day = Shared.midnight(i, after: now)
      let gap = max(0, Shared.days(from: snap.date, to: day))
      var week = snap.week
      var labels = snap.weekLabels
      if gap > 0 && week.count == 7 && labels.count == 7 {
        week = Array(week.dropFirst(min(gap, 7))) + Array(repeating: false, count: min(gap, 7))
        labels = Array(labels.dropFirst(gap % 7)) + Array(labels.prefix(gap % 7))
      }
      return StreakEntry(
        date: i == 0 ? now : day,
        data: StreakData(
          streak: snap.streak(on: day, gap: gap),
          title: snap.streakTitle.isEmpty ? String(localized: "Day streak") : snap.streakTitle,
          text: snap.streakText, start: snap.streakStart, week: week, labels: labels),
        knobs: snap.knobs)
    }
  }
}

struct StreakWidgetView: View {
  @Environment(\.widgetFamily) private var family
  let entry: StreakEntry

  private var size: StreakSize {
    if #available(iOS 16.0, *) {
      if family == .accessoryCircular { return .circular }
      if family == .accessoryInline { return .inline }
    }
    return .small
  }

  var body: some View {
    let link = AstutLink.from("streak", family)
    switch size {
    case .circular:
      StreakView(data: entry.data, size: .circular, look: .tinted)
        .astutDisc()
        .widgetURL(link)
    case .inline:
      StreakView(data: entry.data, size: .inline)
        .astutGround { Color.clear }
        .widgetURL(link)
    case .small:
      Shown { look, margin in
        StreakView(data: entry.data, size: .small, look: look, margin: margin, knobs: entry.knobs)
      }
      .astutGround { AstutLights() }
      .widgetURL(link)
    }
  }
}

struct StreakWidget: Widget {
  let kind = "AstutStreak"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: StreakProvider()) { entry in
      StreakWidgetView(entry: entry)
    }
    .configurationDisplayName("Streak")
    .description("Your days in a row, and the week.")
    .supportedFamilies(StreakWidget.families)
    .contentMarginsDisabled()
  }

  static var families: [WidgetFamily] {
    if #available(iOS 16.0, *) {
      return [.systemSmall, .accessoryCircular, .accessoryInline]
    }
    return [.systemSmall]
  }
}

// MARK: - Today's five

struct FiveEntry: TimelineEntry {
  let date: Date
  let data: FiveData
  var knobs = Knobs()
}

struct FiveProvider: TimelineProvider {
  func placeholder(in context: Context) -> FiveEntry {
    FiveEntry(date: Date(), data: FiveProvider.sample)
  }

  func getSnapshot(in context: Context, completion: @escaping (FiveEntry) -> Void) {
    if let snap = Shared.snapshot() {
      completion(FiveProvider.entries(snap, from: Date())[0])
    } else {
      completion(context.isPreview ? placeholder(in: context) : FiveProvider.asking(from: Date()))
    }
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<FiveEntry>) -> Void) {
    let now = Date()
    completion(
      .turning(
        Shared.snapshot().map { FiveProvider.entries($0, from: now) }
          ?? [FiveProvider.asking(from: now)],
        now: now))
  }

  /// Cards of the bank, for the gallery on a phone the app has not spoken to
  /// yet; Android's pictures there show the same ones (tool/widget_samples.dart).
  static let sample = FiveData(
    title: String(localized: "Today’s five"),
    cards: [
      WidgetCard([
        "topic": "", "subject": "Economics", "color": "#FFE600", "ink": "#10100C", "read": true,
        "question": "Why did container ships get slower?",
      ]),
      WidgetCard([
        "topic": String(localized: "Nature"), "subject": "Nature", "color": "#00D451",
        "ink": "#10100C", "read": true,
        "question": "How long can a drinking straw be?",
      ]),
      WidgetCard([
        "topic": String(localized: "Space"), "subject": "Space", "color": "#2B5CFF",
        "ink": "#FFFFFF",
        "question": "If the Sun vanished, when would Earth stop feeling its pull?",
      ]),
      WidgetCard([
        "topic": "", "subject": "Language", "color": "#00D9D9", "ink": "#10100C",
        "question": "Why does English say molten lava but melted butter?",
      ]),
      WidgetCard([
        "topic": "", "subject": "Thinking", "color": "#F2F1EC", "ink": "#10100C",
        "question": "Do eyes that glance up and to the right give a liar away?",
      ]),
    ],
    ends: ["2/5"])

  static func asking(from now: Date) -> FiveEntry {
    FiveEntry(
      date: now,
      data: FiveData(
        title: String(localized: "Today’s five"), cards: [], ends: [],
        empty: String(localized: "Open Astute to see today’s five here.")))
  }

  /// Today as the app left it, and at each midnight after it the five that
  /// morning opens with, all still to read — dealt by the app before it.
  /// Past the last morning it dealt, the widget says a new five is waiting.
  static func entries(_ snap: Snapshot, from now: Date) -> [FiveEntry] {
    var out: [FiveEntry] = []
    for i in 0...14 {
      let day = Shared.midnight(i, after: now)
      let key = Shared.key(day)
      let date = i == 0 ? now : day
      var data = FiveData(title: snap.fiveTitle, cards: [], ends: [], empty: snap.fiveWaiting)
      if key == snap.date {
        let read = snap.five.filter { $0.read }.count
        data.cards = snap.five
        data.ends = [
          read == snap.five.count && read > 0 ? snap.fiveDone : snap.fiveReadText,
          "\(read)/\(snap.five.count)",
        ]
      } else {
        data.cards = snap.five(key)
        data.ends = [snap.fiveWaiting, "0/\(data.cards.count)"]
      }
      out.append(FiveEntry(date: date, data: data, knobs: snap.knobs))
      if data.cards.isEmpty { break }
    }
    return out
  }
}

struct FiveWidgetView: View {
  @Environment(\.widgetFamily) private var family
  let entry: FiveEntry

  /// Each card opens itself, on Today.
  private var data: FiveData {
    var out = entry.data
    out.cards = entry.data.cards.map { card in
      var linked = card
      linked.link = AstutLink.card("five", family, id: card.id, in: CardPlace.today)
      return linked
    }
    return out
  }

  /// A tap between the cards goes to the next one to read, which is the
  /// card Today is waiting on.
  private var next: URL? {
    if let card = entry.data.cards.first(where: { !$0.read && !$0.id.isEmpty }) {
      return AstutLink.card("five", family, id: card.id, in: CardPlace.today)
    }
    return AstutLink.from("five", family)
  }

  var body: some View {
    let large = family == .systemLarge
    Shown { look, margin in
      FiveView(data: data, large: large, look: look, margin: margin, knobs: entry.knobs)
    }
    .astutGround { Paint.night.color }
    .widgetURL(next)
  }
}

struct FiveWidget: Widget {
  let kind = "AstutFive"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: FiveProvider()) { entry in
      FiveWidgetView(entry: entry)
    }
    .configurationDisplayName("Today’s five")
    .description("The five cards of the day, and how far you are.")
    .supportedFamilies([.systemMedium, .systemLarge])
    .contentMarginsDisabled()
  }
}

// MARK: - Explore

struct ExploreEntry: TimelineEntry {
  let date: Date
  let data: ExploreData
  var knobs = Knobs()
}

struct ExploreProvider: TimelineProvider {
  func placeholder(in context: Context) -> ExploreEntry {
    ExploreEntry(date: Date(), data: ExploreProvider.data(ExploreProvider.sample, turn: 0))
  }

  func getSnapshot(in context: Context, completion: @escaping (ExploreEntry) -> Void) {
    let now = Date()
    let first =
      Shared.snapshot().flatMap { ExploreProvider.entries($0, from: now).first }
      ?? ExploreProvider.entries(WebDays.cached(), from: now).first
    completion(first ?? placeholder(in: context))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<ExploreEntry>) -> Void) {
    let now = Date()
    if let snap = Shared.snapshot() {
      let entries = ExploreProvider.entries(snap, from: now)
      if !entries.isEmpty {
        completion(.turning(entries, now: now))
        return
      }
    }
    WebDays.fetch { days in
      let entries = ExploreProvider.entries(days, from: now)
      if entries.isEmpty {
        // Nothing yet: offline on first run. Try again in half an hour.
        completion(
          Timeline(
            entries: [ExploreEntry(date: now, data: ExploreProvider.data([], turn: 0))],
            policy: .after(now.addingTimeInterval(30 * 60))))
      } else {
        completion(.turning(entries, now: now))
      }
    }
  }

  static func data(_ cards: [WidgetCard], turn: Int, title: String = "") -> ExploreData {
    ExploreData(
      cards: cards, turn: turn, title: title.isEmpty ? String(localized: "Explore") : title,
      empty: String(localized: "Open Astute to see cards from Explore here."))
  }

  /// Cards of the bank, for the gallery on a phone that has none yet.
  static let sample = [
    WidgetCard([
      "topic": String(localized: "Nature"), "subject": "Nature", "color": "#00D451",
      "ink": "#10100C",
      "question": "Why is the world running out of sand?",
    ]),
    WidgetCard([
      "topic": String(localized: "Food"), "subject": "Food", "color": "#FF7A1A",
      "ink": "#10100C",
      "question": "What keeps a loaf rising in a hot oven after its yeast has died?",
    ]),
    WidgetCard([
      "topic": String(localized: "Space"), "subject": "Space", "color": "#2B5CFF",
      "ink": "#FFFFFF",
      "question": "Where does the atmosphere end?",
    ]),
    WidgetCard([
      "topic": String(localized: "Music"), "subject": "Music", "color": "#C13AFF",
      "ink": "#FFFFFF",
      "question": "Why is a well-tuned piano deliberately out of tune?",
    ]),
  ]

  /// From the app: the day's cards from Explore and the next fortnight's, a
  /// day at a time, turning through each.
  static func entries(_ snap: Snapshot, from now: Date) -> [ExploreEntry] {
    entries(from: now, days: 14, title: snap.exploreTitle, knobs: snap.knobs) { snap.explore($0) }
  }

  /// From the site, for a widget the app has not spoken to: a week of it,
  /// and then the site is asked again.
  static func entries(_ days: [String: [WidgetCard]], from now: Date) -> [ExploreEntry] {
    entries(from: now, days: 7, title: "", knobs: Knobs()) { days[$0] ?? [] }
  }

  private static func entries(
    from now: Date, days: Int, title: String, knobs: Knobs, cards: (String) -> [WidgetCard]
  ) -> [ExploreEntry] {
    var out: [ExploreEntry] = []
    for i in 0...days where out.count < Turns.most {
      let day = Shared.midnight(i, after: now)
      let shown = cards(Shared.key(day))
      if shown.isEmpty { continue }
      out += Turns.of(day, from: i == 0 ? now : day, every: knobs.hours).map { turn in
        ExploreEntry(
          date: turn.at, data: data(shown, turn: turn.number, title: title), knobs: knobs)
      }
    }
    return Array(out.prefix(Turns.most))
  }
}

struct ExploreWidgetView: View {
  @Environment(\.widgetFamily) private var family
  let entry: ExploreEntry

  /// Each card opens itself, in Explore.
  private var data: ExploreData {
    var out = entry.data
    out.cards = entry.data.cards.map { card in
      var linked = card
      if !card.id.isEmpty {
        linked.link = AstutLink.card("shelf", family, id: card.id, in: CardPlace.shelf)
      }
      return linked
    }
    return out
  }

  /// A tap between the cards opens Explore.
  var body: some View {
    let large = family == .systemLarge
    Shown { look, margin in
      ExploreView(data: data, large: large, look: look, margin: margin, knobs: entry.knobs)
    }
    .astutGround { Paint.night.color }
    .widgetURL(AstutLink.from("shelf", family, in: CardPlace.shelf))
  }
}

struct ExploreWidget: Widget {
  // The kind it shipped with, when Explore's cards of the day were called
  // today's shelf: one already on a home screen stays there.
  let kind = "AstutShelf"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: ExploreProvider()) { entry in
      ExploreWidgetView(entry: entry)
    }
    .configurationDisplayName("Explore")
    .description("A few cards from Explore, new ones through the day.")
    .supportedFamilies([.systemMedium, .systemLarge])
    .contentMarginsDisabled()
  }
}

// MARK: - The bundle

#if !ASTUT_PREVIEWS
  @main
#endif
struct AstutWidgets: WidgetBundle {
  var body: some Widget {
    TodayCardWidget()
    StreakWidget()
    FiveWidget()
    ExploreWidget()
  }
}

// MARK: - Where a tap goes

/// The link a widget opens the app on: which widget it was — "card.systemSmall",
/// "streak.accessoryCircular" — so the app can say which widgets bring
/// readers in, and, for a card, which card and where it lives, so the app
/// opens exactly that card.
enum AstutLink {
  /// A tap on no card in particular: the streak, the room between cards.
  static func from(_ kind: String, _ family: WidgetFamily, in place: String? = nil) -> URL? {
    link(kind, family, card: nil, in: place)
  }

  /// A tap on a card: one of today's five ("today") or one of Explore's
  /// ("shelf").
  static func card(_ kind: String, _ family: WidgetFamily, id: String, in place: String) -> URL? {
    link(kind, family, card: id.isEmpty ? nil : id, in: place)
  }

  private static func link(
    _ kind: String, _ family: WidgetFamily, card: String?, in place: String?
  ) -> URL? {
    var parts = URLComponents()
    parts.scheme = "astute"
    parts.host = "widget"
    var items = [URLQueryItem(name: "from", value: "\(kind).\(family)")]
    if let card { items.append(URLQueryItem(name: "card", value: card)) }
    if let place { items.append(URLQueryItem(name: "in", value: place)) }
    parts.queryItems = items
    return parts.url
  }
}

// MARK: - Grounds, margins and looks

/// How the phone is showing the widget, and the margin it would give it.
///
/// The widgets draw to their own edge (`contentMarginsDisabled`) and keep the
/// phone's margin by hand, so a long question can come a little nearer the
/// edge before it is made smaller.
struct Shown<Content: View>: View {
  @ViewBuilder let content: (Look, CGFloat) -> Content

  var body: some View {
    if #available(iOS 17.0, *) {
      ShownNow(content: content)
    } else {
      // Before iOS 17 a widget is always in its own colours, on its own
      // ground, and keeps its own margins.
      content(.full, 16)
    }
  }
}

/// A tinted or a clear Home Screen draws the widget in one colour, and takes
/// its ground away; StandBy and an iPad's Lock Screen take the ground alone.
@available(iOS 17.0, *)
private struct ShownNow<Content: View>: View {
  @Environment(\.widgetRenderingMode) private var mode
  @Environment(\.showsWidgetContainerBackground) private var grounded
  @Environment(\.widgetContentMargins) private var margins
  let content: (Look, CGFloat) -> Content

  var body: some View {
    content(mode != .fullColor ? .tinted : grounded ? .full : .bare, margins.leading)
  }
}

extension View {
  /// The widget's ground. iOS 17 wants it declared as the container's
  /// background, so that it can take it away; before that the widget paints
  /// itself.
  @ViewBuilder
  func astutGround<B: View>(@ViewBuilder _ ground: () -> B) -> some View {
    if #available(iOS 17.0, *) {
      self.containerBackground(for: .widget) { ground() }
    } else {
      self.background(ground())
    }
  }

  /// The lock screen's round widgets sit on the system's own disc.
  @ViewBuilder
  func astutDisc() -> some View {
    if #available(iOS 17.0, *) {
      self.containerBackground(for: .widget) { AccessoryWidgetBackground() }
    } else {
      self.modifier(AccessoryDisc())
    }
  }
}

/// Before iOS 17 the disc is drawn under the widget by hand; before 16
/// there is no lock screen to draw it on.
private struct AccessoryDisc: ViewModifier {
  @ViewBuilder
  func body(content: Content) -> some View {
    if #available(iOS 16.0, *) {
      ZStack {
        AccessoryWidgetBackground()
        content
      }
    } else {
      content
    }
  }
}
