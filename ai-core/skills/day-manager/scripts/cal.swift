// Apple Calendar helper (EventKit).
// Usage:
//   cal calendars
//   cal events [YYYY-MM-DD] [days]          default: today, 1 day
//   cal add "Title" YYYY-MM-DDTHH:MM YYYY-MM-DDTHH:MM [calendar name]
import EventKit
import Foundation

let store = EKEventStore()
let args = Array(CommandLine.arguments.dropFirst())

func fail(_ msg: String) -> Never {
    FileHandle.standardError.write((msg + "\n").data(using: .utf8)!)
    exit(1)
}

func requestAccess() {
    let sem = DispatchSemaphore(value: 0)
    var granted = false
    store.requestFullAccessToEvents { ok, _ in granted = ok; sem.signal() }
    sem.wait()
    if !granted {
        fail("Calendar access denied. Open System Settings > Privacy & Security > Calendars and turn on full access for DayManagerCal, then retry.")
    }
}

let dayFmt = DateFormatter()
dayFmt.dateFormat = "yyyy-MM-dd"
let stampFmt = DateFormatter()
stampFmt.dateFormat = "yyyy-MM-dd'T'HH:mm"
let timeFmt = DateFormatter()
timeFmt.dateFormat = "HH:mm"

requestAccess()

switch args.first ?? "events" {
case "calendars":
    for c in store.calendars(for: .event) {
        print("\(c.title)\t\(c.source.title)\t\(c.allowsContentModifications ? "writable" : "read-only")")
    }

case "events":
    var start = Calendar.current.startOfDay(for: Date())
    if args.count > 1 {
        guard let d = dayFmt.date(from: args[1]) else { fail("Bad date: \(args[1])") }
        start = d
    }
    let days = args.count > 2 ? (Int(args[2]) ?? 1) : 1
    let end = Calendar.current.date(byAdding: .day, value: days, to: start)!
    let pred = store.predicateForEvents(withStart: start, end: end, calendars: nil)
    let events = store.events(matching: pred).sorted { $0.startDate < $1.startDate }
    var current = ""
    for e in events {
        let day = dayFmt.string(from: e.startDate)
        if day != current { print("## \(day)"); current = day }
        let when = e.isAllDay ? "all-day" : "\(timeFmt.string(from: e.startDate))-\(timeFmt.string(from: e.endDate))"
        var line = "\(when)\t\(e.title ?? "(no title)")\t[\(e.calendar.title)]"
        if let loc = e.location, !loc.isEmpty { line += "\t@ \(loc)" }
        print(line)
    }
    if events.isEmpty { print("No events.") }

case "add":
    guard args.count >= 4,
          let s = stampFmt.date(from: args[2]),
          let en = stampFmt.date(from: args[3]) else {
        fail("Usage: cal add \"Title\" YYYY-MM-DDTHH:MM YYYY-MM-DDTHH:MM [calendar]")
    }
    let e = EKEvent(eventStore: store)
    e.title = args[1]
    e.startDate = s
    e.endDate = en
    if args.count > 4 {
        guard let c = store.calendars(for: .event).first(where: { $0.title == args[4] }) else {
            fail("No calendar named \(args[4])")
        }
        e.calendar = c
    } else {
        e.calendar = store.defaultCalendarForNewEvents
    }
    do { try store.save(e, span: .thisEvent) } catch { fail("Save failed: \(error)") }
    print("Added: \(args[1]) \(args[2]) to \(args[3]) [\(e.calendar.title)]")

default:
    fail("Unknown command. Use: calendars | events | add")
}
