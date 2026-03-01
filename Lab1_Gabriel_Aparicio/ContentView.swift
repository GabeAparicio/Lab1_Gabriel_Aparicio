//
//  ContentView.swift
//  Lab1_Gabriel_Aparicio
//
//  Assignment 01
//  Created by Gabriel Aparicio
//  Student ID: 101419420
//  COMP 3097 - Mobile Application Dev
//

import SwiftUI
internal import Combine
import UIKit

struct ContentView: View {
    // Game state
    @State private var currentNumber: Int = Int.random(in: 2...200)
    @State private var correctCount: Int = 0
    @State private var wrongCount: Int = 0
    @State private var attempts: Int = 0
    @State private var showChoiceMarks: Bool = false
    @State private var correctIsPrime: Bool = false

    // UI feedback
    @State private var showMark: Bool = false
    @State private var wasUserCorrect: Bool = false

    // Timer / round control
    @State private var secondsLeft: Int = 5
    @State private var didAnswerThisRound: Bool = false
    @State private var showSummaryAlert: Bool = false
    @State private var correctInSet: Int = 0
    @State private var wrongInSet: Int = 0
    
    private var roundInSet: Int {
        let mod = attempts % 10
        return mod == 0 ? 10 : mod
    }

    // 1-second ticking timer
    private let tick = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 24) {

            Spacer()

            Text("\(currentNumber)")
                .font(.system(size: 72, weight: .thin))
                .monospacedDigit()
                .padding(.top, 30)

            Text("Time left: \(secondsLeft)s")
                .font(.system(size: 18, weight: .regular))
                .opacity(0.8)
            ProgressView(value: Double(secondsLeft), total: 5)
                .padding(.horizontal)
                .padding(.bottom, 6)
            Text("Tap Prime or Not Prime before time runs out. No tap counts as a wrong answer.")
                .font(.system(size: 13))
                .opacity(0.6)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal)

            VStack(spacing: 18) {
                ChoiceButton(
                    title: "Prime",
                    background: .blue,
                    disabled: didAnswerThisRound,
                    showMark: showChoiceMarks,
                    markSystemName: correctIsPrime ? "checkmark.circle.fill" : "xmark.circle.fill",
                    markColor: correctIsPrime ? .green : .red
                ) {
                    userAnswered(isPrimeChoice: true)
                }

                ChoiceButton(
                    title: "Not Prime",
                    background: .orange,
                    disabled: didAnswerThisRound,
                    showMark: showChoiceMarks,
                    markSystemName: correctIsPrime ? "xmark.circle.fill" : "checkmark.circle.fill",
                    markColor: correctIsPrime ? .red : .green
                ) {
                    userAnswered(isPrimeChoice: false)
                }
            }
            .padding(.horizontal)
            .disabled(didAnswerThisRound)
            .opacity(didAnswerThisRound ? 0.6 : 1.0)

            Spacer()

            if showMark {
                Image(systemName: wasUserCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundColor(wasUserCorrect ? .green : .red)
                    .font(.system(size: 90, weight: .bold))
                    .padding(.bottom, 30)
            } else {
                Color.clear
                    .frame(height: 90)
                    .padding(.bottom, 30)
            }

            Text("Attempt \(roundInSet) / 10")
                .font(.system(size: 14))
                .opacity(0.7)

            HStack(spacing: 16) {
                Text("✅ \(correctCount)")
                Text("❌ \(wrongCount)")
                Text("Attempts: \(attempts)")
            }
            .font(.system(size: 16))
            .padding(.bottom, 16)
        }
        .padding()
        .onReceive(tick) { _ in
            handleTimerTick()
        }
        .alert("Attempts Summary", isPresented: $showSummaryAlert) {
            Button("OK") { }
        } message: {
            Text("""
            Last 10 Attempts:
            Correct: \(correctInSet)
            Wrong: \(wrongInSet)

            Total:
            Correct: \(correctCount)
            Wrong: \(wrongCount)
            """)        }
        .onAppear {
            startNewRound()
        }
        Button("Reset Stats") {
            correctCount = 0
            wrongCount = 0
            attempts = 0
            showMark = false
            showChoiceMarks = false
            didAnswerThisRound = false
            secondsLeft = 5
            startNewRound()
        }
        .font(.system(size: 16, weight: .medium))
        .padding(.vertical, 10)
        .padding(.horizontal, 18)
        .background(Color.gray.opacity(0.15))
        .cornerRadius(12)
    }

    // MARK: - Timer / Round Logic

    private func handleTimerTick() {
        if showSummaryAlert { return }
        // Count down each second
        if secondsLeft > 0 {
            secondsLeft -= 1
        }

        // When timer hits 0, advance round
        if secondsLeft == 0 {
            if !didAnswerThisRound {
                recordWrongDueToTimeout()

                // Give UI time to show ❌ and choice marks before switching numbers
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                    advanceToNextRound()
                }
            } else {
                advanceToNextRound()
            }
        }
    }

    private func startNewRound() {
        secondsLeft = 5
        didAnswerThisRound = false
        showMark = false
        showChoiceMarks = false

        withAnimation(.easeInOut(duration: 0.2)) {
            currentNumber = Int.random(in: 2...200)
        }

        correctIsPrime = currentNumber.isPrime
    }

    private func advanceToNextRound() {
        // Alert after every 10 attempts
        if attempts > 0, attempts % 10 == 0 {
            showSummaryAlert = true

            // Reset per-set counters for next group of 10
            correctInSet = 0
            wrongInSet = 0
        }
        startNewRound()
    }

    // MARK: - User Actions

    private func userAnswered(isPrimeChoice: Bool) {
        guard !didAnswerThisRound else { return }
        didAnswerThisRound = true
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        showChoiceMarks = true

        let actualPrime = currentNumber.isPrime
        wasUserCorrect = (isPrimeChoice == actualPrime)
        showMark = true

        if wasUserCorrect {
            correctCount += 1
            correctInSet += 1
        } else {
            wrongCount += 1
            wrongInSet += 1
        }

        attempts += 1

        // Show mark briefly, but DO NOT skip to next number immediately.
        // The timer will advance the round when it reaches 0.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            // keep mark visible for a moment (optional), then hide
            showMark = false
        }
    }

    private func recordWrongDueToTimeout() {
        UINotificationFeedbackGenerator().notificationOccurred(.error)
        showChoiceMarks = true
        wasUserCorrect = false
        showMark = true
        wrongCount += 1
        wrongInSet += 1
        attempts += 1

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            showMark = false
        }
    }


}
private struct ChoiceButton: View {
    let title: String
    let background: Color
    let disabled: Bool
    let showMark: Bool
    let markSystemName: String
    let markColor: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                Spacer()
                if showMark {
                    Image(systemName: markSystemName)
                        .foregroundColor(markColor)
                }
            }
            .font(.system(size: 22, weight: .medium))
            .frame(maxWidth: .infinity)
            .padding()
            .background(background.opacity(0.2))
            .cornerRadius(12)
        }
        .disabled(disabled)
        .opacity(disabled ? 0.6 : 1.0)
    }
}

private extension Int {
    var isPrime: Bool {
        if self < 2 { return false }
        if self == 2 { return true }
        if self % 2 == 0 { return false }
        let limit = Int(Double(self).squareRoot())
        if limit < 3 { return true }
        for i in stride(from: 3, through: limit, by: 2) {
            if self % i == 0 { return false }
        }
        return true
    }
}

#Preview {
    ContentView()
}
