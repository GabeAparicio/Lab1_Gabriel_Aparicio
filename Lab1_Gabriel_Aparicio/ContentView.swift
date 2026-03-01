//
//  ContentView.swift
//  Lab1_Gabriel_Aparicio
//
//  Created by Gabriel Aparicio
//

import SwiftUI

struct ContentView: View {
    // Game state
    @State private var currentNumber: Int = Int.random(in: 2...200)
    @State private var correctCount: Int = 0
    @State private var wrongCount: Int = 0
    @State private var attempts: Int = 0

    // UI feedback
    @State private var showMark: Bool = false
    @State private var wasUserCorrect: Bool = false

    var body: some View {
        VStack(spacing: 24) {

            Spacer()

            Text("\(currentNumber)")
                .font(.system(size: 64, weight: .light))
                .padding(.top, 40)

            VStack(spacing: 18) {
                Button {
                    userAnswered(isPrimeChoice: true)
                } label: {
                    Text("Prime")
                        .font(.system(size: 28, weight: .light))
                }

                Button {
                    userAnswered(isPrimeChoice: false)
                } label: {
                    Text("not Prime")
                        .font(.system(size: 28, weight: .light))
                }
            }
            .buttonStyle(.plain)

            Spacer()

            if showMark {
                Image(systemName: wasUserCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 90, weight: .bold))
                    .padding(.bottom, 40)
            } else {
                // Keeps layout consistent even when mark hidden
                Color.clear
                    .frame(height: 90)
                    .padding(.bottom, 40)
            }

            HStack(spacing: 16) {
                Text("✅ \(correctCount)")
                Text("❌ \(wrongCount)")
            }
            .font(.system(size: 16))
            .padding(.bottom, 16)
        }
        .padding()
    }

    private func userAnswered(isPrimeChoice: Bool) {
        let actualPrime = isPrime(currentNumber)
        wasUserCorrect = (isPrimeChoice == actualPrime)
        showMark = true

        if wasUserCorrect {
            correctCount += 1
        } else {
            wrongCount += 1
        }

        attempts += 1

        // Next number (we’ll add timer logic later)
        currentNumber = Int.random(in: 2...200)
        // Hide mark shortly after (optional)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            showMark = false
        }
    }

    private func isPrime(_ n: Int) -> Bool {
        if n < 2 { return false }
        if n == 2 { return true }
        if n % 2 == 0 { return false }
        let limit = Int(Double(n).squareRoot())
        if limit < 3 { return true }
        for i in stride(from: 3, through: limit, by: 2) {
            if n % i == 0 { return false }
        }
        return true
    }
}

#Preview {
    ContentView()
}
