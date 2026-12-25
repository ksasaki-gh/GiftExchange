//
//  DrawEngine.swift
//  GiftExchange
//
//  Created by EverGreen on 2026/04/30.
//

import Foundation

enum DrawError: LocalizedError {
    case notEnoughParticipants
    case failedToDraw

    var errorDescription: String? {
        switch self {
        case .notEnoughParticipants:
            return "参加者は2人以上必要です。"
        case .failedToDraw:
            return "試行上限までに条件を満たす組み合わせが見つかりませんでした。もう一度お試しください。"
        }
    }
}

struct DrawEngine {
    static func draw(
        participants: [Participant],
        previousResults: [DrawResult] = [],
        blockedResults: [[DrawResult]] = []
    ) throws -> [DrawResult] {
        guard participants.count >= 2 else {
            throw DrawError.notEnoughParticipants
        }

        var bestResults: [DrawResult] = []
        var bestScore = Int.min

        for _ in 0..<3000 {
            let receivers = participants
            let givers = participants.shuffled()

            var results: [DrawResult] = []
            var isValid = true
            var score = 0

            for index in receivers.indices {
                let receiver = receivers[index]
                let giver = givers[index]

                // 絶対条件：自分のプレゼントは禁止
                if receiver.name == giver.name {
                    isValid = false
                    break
                }

                let giftGenre = giver.broughtGenre
                score += scoreFor(receiver: receiver, giftGenre: giftGenre)

                results.append(
                    DrawResult(
                        receiverName: receiver.name,
                        giverName: giver.name,
                        giftGenre: giftGenre
                    )
                )
            }
                
            let samePattern = isSamePattern(results, previousResults)

            if samePattern && participants.count > 2 {
                continue
            }
            
            if isSameAsAnyHistory(results, histories: blockedResults) {
                continue
            }
            
            if isValid && score > bestScore {
                bestScore = score
                bestResults = results
            }
        }

        guard !bestResults.isEmpty else {
            throw DrawError.failedToDraw
        }

        return bestResults
    }

    private static func scoreFor(receiver: Participant, giftGenre: String) -> Int {
        var score = 0

        let wanted = receiver.wantedGenre.trimmingCharacters(in: .whitespacesAndNewlines)
        let ng = receiver.ngGenre.trimmingCharacters(in: .whitespacesAndNewlines)
        let gift = giftGenre.trimmingCharacters(in: .whitespacesAndNewlines)

        if !wanted.isEmpty && wanted == gift {
            score += 20
        }

        if !ng.isEmpty && ng == gift {
            score -= 100
        }

        return score
    }
    
    private static func isSamePattern(
        _ lhs: [DrawResult],
        _ rhs: [DrawResult]
    ) -> Bool {

        guard !rhs.isEmpty else {
            return false
        }

        guard lhs.count == rhs.count else {
            return false
        }

        for result in lhs {
            guard rhs.contains(where: {
                $0.receiverName == result.receiverName &&
                $0.giverName == result.giverName
            }) else {
                return false
            }
        }

        return true
    }
    
    private static func containsSamePair(
        _ results: [DrawResult],
        in histories: [[DrawResult]]
    ) -> Bool {
        for history in histories {
            for result in results {
                if history.contains(where: {
                    $0.receiverName == result.receiverName &&
                    $0.giverName == result.giverName
                }) {
                    return true
                }
            }
        }

        return false
    }
    
    private static func isSameAsAnyHistory(
        _ results: [DrawResult],
        histories: [[DrawResult]]
    ) -> Bool {
        for history in histories {
            if isSamePattern(results, history) {
                return true
            }
        }
        return false
    }
}
