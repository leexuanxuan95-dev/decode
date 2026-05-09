import Foundation

/// A relationship preset that biases decoding and reply generation.
///
/// Each preset carries a `culture` (cross-cultural calibration), a `power`
/// dynamic (peer / subordinate / authority), and an `intimacy` level
/// (stranger → partner). The engine reads these to pick template families.
struct Relationship: Codable, Hashable, Identifiable {
    enum Culture: String, Codable, CaseIterable {
        case chinese, western, japanese, korean, southAsian, latin, mena, mixed
    }

    enum Power: String, Codable, CaseIterable {
        /// You report to them
        case authority
        /// They report to you
        case subordinate
        /// Roughly symmetrical
        case peer
    }

    enum Intimacy: String, Codable, CaseIterable {
        case stranger, acquaintance, colleague, friend, family, partner
    }

    enum Role: String, Codable, CaseIterable, Identifiable {
        case momChinese, momWestern, dad, boss, coworker, partner5y, motherInLaw,
             clientJapan, landlord, friend, sibling, exPartner, teacher, customer

        var id: String { rawValue }

        var defaultLabel: String {
            switch self {
            case .momChinese:    return "mom (chinese)"
            case .momWestern:    return "mom (western)"
            case .dad:           return "dad"
            case .boss:          return "boss"
            case .coworker:      return "coworker"
            case .partner5y:     return "partner (5y)"
            case .motherInLaw:   return "mother-in-law"
            case .clientJapan:   return "client (japan)"
            case .landlord:      return "landlord"
            case .friend:        return "friend"
            case .sibling:       return "sibling"
            case .exPartner:     return "ex"
            case .teacher:       return "teacher"
            case .customer:      return "customer"
            }
        }

        var culture: Culture {
            switch self {
            case .momChinese:  return .chinese
            case .clientJapan: return .japanese
            default:           return .western
            }
        }

        var power: Power {
            switch self {
            case .boss, .teacher, .clientJapan, .customer, .landlord, .momChinese, .momWestern, .dad, .motherInLaw:
                return .authority
            case .partner5y, .coworker, .friend, .sibling, .exPartner:
                return .peer
            }
        }

        var intimacy: Intimacy {
            switch self {
            case .partner5y:                                  return .partner
            case .momChinese, .momWestern, .dad, .sibling:    return .family
            case .motherInLaw:                                return .family
            case .friend, .exPartner:                         return .friend
            case .coworker, .boss, .teacher:                  return .colleague
            case .clientJapan, .customer:                     return .acquaintance
            case .landlord:                                   return .stranger
            }
        }
    }

    let id: UUID
    var role: Role
    /// User-editable label, e.g. "mom" or "Lin (mgr)".
    var label: String
    /// Auto-built memory line e.g. "uses 随便 to mean tired".
    var learnedSummary: String
    var createdAt: Date
    var lastUsedAt: Date

    init(id: UUID = UUID(),
         role: Role,
         label: String? = nil,
         learnedSummary: String = "",
         createdAt: Date = Date(),
         lastUsedAt: Date = Date()) {
        self.id = id
        self.role = role
        self.label = label ?? role.defaultLabel
        self.learnedSummary = learnedSummary
        self.createdAt = createdAt
        self.lastUsedAt = lastUsedAt
    }

    static let defaults: [Relationship] = Role.allCases.prefix(9).map { Relationship(role: $0) }
}
