//
//  WellDoneView.swift
//  L- New
//
//  Created by Maram on 04/05/1447 AH.
//

import SwiftUI

struct WellDoneView: View {
    @ObservedObject var viewModel: CalendarViewModel
    @Binding var showPicker: Bool
    @EnvironmentObject private var goalManager: GoalManager

    @State private var goalCompleted = false
    private let testMode = true

    var body: some View {
        VStack(spacing: 12) {

            // MARK: - Header
            HStack {
                HStack(spacing: 4) {
                    Text(viewModel.currentMonthYear)
                        .font(.title3.weight(.semibold))
                        .foregroundColor(.white)

                    Button {
                        withAnimation(.spring()) { showPicker.toggle() }
                    } label: {
                        Image(systemName: showPicker ? "chevron.down" : "chevron.right")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.orange)
                    }
                }
                Spacer()

                HStack(spacing: 14) {
                    Button(action: viewModel.previousWeek) {
                        Image(systemName: "chevron.left").foregroundColor(.orange)
                    }
                    Button(action: viewModel.nextWeek) {
                        Image(systemName: "chevron.right").foregroundColor(.orange)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.top, 6)

            // MARK: - Calendar
            if !viewModel.daysOfWeek.isEmpty {
                HStack(spacing: 8) {
                    ForEach(viewModel.daysOfWeek) { day in
                        VStack(spacing: 6) {
                            Text(day.dayName)
                                .font(.caption)
                                .foregroundColor(.gray)

                            let circleColor = colorForDate(day.date)
                            let textColor = textColorForDate(day.date)
                            let weight = fontWeightForDate(day.date)
                            let size = fontSizeForDate(day.date)

                            Text(day.dayNumber)
                                .font(.system(size: size, weight: weight))
                                .frame(width: 42, height: 42)
                                .background(Circle().fill(circleColor))
                                .foregroundColor(textColor)
                                .onTapGesture {
                                    withAnimation(.easeInOut(duration: 0.25)) {
                                        viewModel.selectDate(day.date)
                                    }
                                }
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(.horizontal)
            }

            // MARK: - Stats
            HStack(spacing: 20) {
                HStack {
                    Image(systemName: "flame.fill")
                        .foregroundColor(.orange)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(goalManager.currentGoal?.learnedDates.count ?? 0)")
                            .font(.title3.bold())
                            .foregroundColor(.white)
                        Text("Days Learned")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                .frame(maxWidth: .infinity)

                HStack {
                    Image(systemName: "snowflake")
                        .foregroundColor(.blue)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(goalManager.currentGoal?.freezedDates.count ?? 0)")
                            .font(.title3.bold())
                            .foregroundColor(.white)
                        Text("Days Freezed")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .padding()
            .background(Color.gray.opacity(0.15))
            .cornerRadius(16)
            .padding(.horizontal)

            Spacer()

            // MARK: - Bottom Section
            if goalCompleted {
               VStack(spacing: 18) {
                    Image(systemName: "hands.clap.fill")
                        .font(.system(size: 68))
                        .foregroundColor(.orange)

                    Text("Well done!")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)

                    Text("Goal completed! Start learning again or set a new learning goal.")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)

                    Button {
                        goalManager.resetGoal()
                        print("🟢 Set new goal tapped")
                    } label: {
                        Text("Set new learning goal")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.orange)
                            .cornerRadius(12)
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 30)

                    Button {
                        resetSameGoal()
                    } label: {
                        Text("Set same learning goal and duration")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                }
                .padding(.bottom, 50)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            } else {

                VStack(spacing: 20) {
                    Button {
                        goalManager.markDateAsLearned(Date())
                        checkGoalCompletion()
                    } label: {
                        Text("Learned Today")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.orange)
                            .cornerRadius(12)
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 30)

                    Button {
                        goalManager.markDateAsFreezed(Date())
                        checkGoalCompletion()
                    } label: {
                        Text("Freeze Day")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                }
                .padding(.bottom, 50)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
        .background(Color.black.ignoresSafeArea())
        .onAppear {
            if goalManager.currentGoal == nil {
                let tempGoal = GoalModel(skillName: "Swift", duration: .weekly)
                goalManager.setCurrentGoal(tempGoal)
            }
            checkGoalCompletion()
        }
        .animation(.easeInOut(duration: 0.3), value: goalCompleted)
    }

    // MARK: - Goal Completion Logic
    private func checkGoalCompletion() {
        guard let goal = goalManager.currentGoal else { return }
        let learned = goal.learnedDates.count
        let freezed = goal.freezedDates.count

        if testMode {
            if (learned + freezed) >= 1 {
                withAnimation { goalCompleted = true }
                return
            }
        }

        let requiredDays: Int
        switch goal.duration {
        case .weekly: requiredDays = 7
        case .monthly: requiredDays = 30
        case .yearly: requiredDays = 365
        }

        if (learned + freezed) >= requiredDays {
            withAnimation { goalCompleted = true }
        }
    }

    // MARK: - Reset Goal
    private func resetSameGoal() {
        guard let goal = goalManager.currentGoal else { return }
        goal.isCompleted = false
        goal.startDate = Date()
        goal.lastLoggedDate = nil
        goal.currentStreak = 0
        goalManager.setCurrentGoal(goal)
        goalCompleted = false
    }

    // MARK: - Calendar ]
    private func colorForDate(_ date: Date) -> Color {
        let cal = Calendar.current
        let goal = goalManager.currentGoal
        let isLearned = goal?.learnedDates.contains { cal.isDate($0, inSameDayAs: date) } ?? false
        let isFreezed = goal?.freezedDates.contains { cal.isDate($0, inSameDayAs: date) } ?? false
        let isToday = cal.isDateInToday(date)

        if isLearned { return Color("Color").opacity(0.8) }
        if isFreezed { return Color("Freez").opacity(0.3) }
        if isToday { return .orange.opacity(0.4) }
        return .clear
    }

    private func textColorForDate(_ date: Date) -> Color {
        let cal = Calendar.current
        let goal = goalManager.currentGoal
        let isLearned = goal?.learnedDates.contains { cal.isDate($0, inSameDayAs: date) } ?? false
        let isFreezed = goal?.freezedDates.contains { cal.isDate($0, inSameDayAs: date) } ?? false
        let isToday = cal.isDateInToday(date)

        if isLearned || isFreezed || isToday {
            return .white
        } else {
            return .gray.opacity(0.7)
        }
    }

    private func fontWeightForDate(_ date: Date) -> Font.Weight {
        let cal = Calendar.current
        let goal = goalManager.currentGoal
        let isLearned = goal?.learnedDates.contains { cal.isDate($0, inSameDayAs: date) } ?? false
        let isFreezed = goal?.freezedDates.contains { cal.isDate($0, inSameDayAs: date) } ?? false
        let isToday = cal.isDateInToday(date)

        return (isToday || isLearned || isFreezed) ? .bold : .regular
    }

    private func fontSizeForDate(_ date: Date) -> CGFloat {
        let cal = Calendar.current
        let goal = goalManager.currentGoal
        let isLearned = goal?.learnedDates.contains { cal.isDate($0, inSameDayAs: date) } ?? false
        let isFreezed = goal?.freezedDates.contains { cal.isDate($0, inSameDayAs: date) } ?? false
        return (isLearned || isFreezed) ? 20 : 17
    }
}

#Preview {
    WellDoneView(viewModel: CalendarViewModel(), showPicker: .constant(false))
        .environmentObject(GoalManager.shared)
        .preferredColorScheme(.dark)
}
