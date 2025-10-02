//
//  ContentView.swift
//  МultiplicationТables
//
//  Created by Veselin Nikolov on 1.10.25.
//

import SwiftUI

struct Question {
    let text: String
    let answer: Int
}

struct TitleStyled: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.title.bold())
            .foregroundColor(.white)
            .padding(.bottom, 5)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

extension View {
    func TitleStyle() -> some View {
        modifier(TitleStyled())
    }
}

struct ContentView: View {
    @State private var questions: [Question] = []
    @State private var tablesUpTo = Int.random(in: 2...12)
    @State private var questionSize = Int.random(in: 1...20)
    @State private var currentQuestionIndex = 0
    @State private var answer: String = ""

    @State private var showResult: String = ""
    @State private var showingAlert: Bool = false
    @State private var isCorrect: Bool = false

    @State private var gameEnded: Bool = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [.yellow, .gray],
                startPoint: .topLeading,
                endPoint: .bottomLeading
            )
            .edgesIgnoringSafeArea(.all)

            VStack {
                Section {
                    Stepper(
                        "Questions size: \(questionSize)",
                        value: $questionSize,
                        in: 1...20,
                        step: 1
                    )
                    .foregroundStyle(.black)
                    .onChange(of: questionSize, initial: true) { _, _ in
                        startGame()
                    }
                } header: {
                    Text("Questions per Game")
                        .TitleStyle()
                }
                .padding(.bottom, 20)

                Section {
                    Stepper(
                        "Tables up to: \(tablesUpTo)",
                        value: $tablesUpTo,
                        in: 2...12,
                        step: 1
                    )
                    .foregroundStyle(.black)
                    .onChange(of: tablesUpTo, initial: true) { _, _ in
                        startGame()
                    }
                } header: {
                    Text("Difficulty Level")
                        .TitleStyle()
                }
                .padding(.bottom, 20)

                Section {
                    if questions.count > currentQuestionIndex {
                        Text(questions[currentQuestionIndex].text)
                            .font(.title2)
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                } header: {
                    Text("Question")
                        .TitleStyle()
                }
                .padding(.bottom, 20)

                Section {
                    TextField("Enter your answer", text: $answer)
                        .keyboardType(.numberPad)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 25)
                                .fill(Color.white)
                                .shadow(radius: 2)
                        )
                } header: {
                    Text("Answer")
                        .TitleStyle()
                }
                .padding(.bottom, 20)

                Button("Check Answer") {
                    showingAlert = true
                    checkAnswer()
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 25)
                        .fill(.blue)
                )
                .foregroundColor(.white)
                .font(.title3.bold())
            }
            .padding()
            .onAppear(perform: startGame)
            .alert("Result", isPresented: $showingAlert) {
                Button("OK") {
                    if !gameEnded {
                        nextQuestion()
                    }
                }
            } message: {
                Text("You're \(showResult)")
            }
        }
        .alert(
            "Game Over!",
            isPresented: $gameEnded,
            actions: {
                Button("Start New Game", action: reset)
            },
            message: {
                Text("You finished the game!")
            }
        )
    }

    // Generate questions
    func generateQuestions(maxNumber: Int, questionSize: Int) -> [Question] {
        var generatedQuestions: [Question] = []
        for _ in 0..<questionSize {
            let firstNumber = Int.random(in: 1...maxNumber)
            let secondNumber = Int.random(in: 1...12)
            let questionText = "What is \(firstNumber) x \(secondNumber)?"
            let answer = firstNumber * secondNumber
            generatedQuestions.append(
                Question(text: questionText, answer: answer)
            )
        }
        return generatedQuestions
    }

    // Start Game
    func startGame() {
        questions = generateQuestions(
            maxNumber: tablesUpTo,
            questionSize: questionSize
        )
        currentQuestionIndex = 0
        gameEnded = false
    }

    // Check answer
    func checkAnswer() {
        if let userAnswer = Int(answer) {
            if userAnswer == questions[currentQuestionIndex].answer {
                showResult = "Correct"
                isCorrect = true
            } else {
                showResult = """
                    Incorrect
                    The correct answer is: \(questions[currentQuestionIndex].answer)
                    """
                isCorrect = false
            }
            showingAlert = true
        } else {
            showResult = "Incorrect Input!"
            showingAlert = true
            isCorrect = false
        }
    }

    // Next question
    func nextQuestion() {
        if currentQuestionIndex < questions.count - 1 {
            currentQuestionIndex += 1
            answer = ""
        } else {
            gameEnded = true
        }
    }

    //Reset
    func reset() {
        startGame()
        gameEnded = false
        isCorrect = false
        showResult = ""
    }
}

#Preview {
    ContentView()
}
