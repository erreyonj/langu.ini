import Foundation

enum SRSRating: Int, Sendable {
    case again = 0
    case hard = 1
    case good = 2
    case easy = 3

    static func from(score: Double) -> SRSRating {
        switch score {
        case 0.95...: return .easy
        case 0.75..<0.95: return .good
        case 0.40..<0.75: return .hard
        default: return .again
        }
    }
}

/// Classic SM-2–style interval updates for Anki-like scheduling.
struct SRSScheduler: Sendable {
    func apply(rating: SRSRating, to card: SRSCard, now: Date = Date()) -> SRSCard {
        var next = card
        switch rating {
        case .again:
            next.reps = 0
            next.lapses += 1
            next.intervalDays = 0
            next.ease = max(1.3, next.ease - 0.2)
            next.dueAt = now.addingTimeInterval(60)
        case .hard:
            next.reps += 1
            next.ease = max(1.3, next.ease - 0.15)
            next.intervalDays = max(1, next.intervalDays * 1.2)
            next.dueAt = now.addingTimeInterval(next.intervalDays * 86_400)
        case .good:
            next.reps += 1
            if next.intervalDays < 1 {
                next.intervalDays = 1
            } else if next.intervalDays < 6 {
                next.intervalDays = 6
            } else {
                next.intervalDays = next.intervalDays * next.ease
            }
            next.dueAt = now.addingTimeInterval(next.intervalDays * 86_400)
        case .easy:
            next.reps += 1
            next.ease += 0.15
            if next.intervalDays < 1 {
                next.intervalDays = 4
            } else {
                next.intervalDays = next.intervalDays * next.ease * 1.3
            }
            next.dueAt = now.addingTimeInterval(next.intervalDays * 86_400)
        }
        return next
    }

    func newCard(deviceId: String, itemKind: String, itemId: UUID, now: Date = Date()) -> SRSCard {
        SRSCard(
            id: UUID(),
            deviceId: deviceId,
            itemKind: itemKind,
            itemId: itemId,
            ease: 2.5,
            intervalDays: 0,
            dueAt: now,
            reps: 0,
            lapses: 0
        )
    }
}
