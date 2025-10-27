////
////
////
////

//import SwiftUI
//import Combine
//
//public struct MainView: View {
//    // ViewModels / State
//    @StateObject private var viewModel = CalendarViewModel()
//    @State private var showPicker = false
//    @State private var tempMonth: Int = Calendar.current.component(.month, from: Date())
//    @State private var tempYear: Int = Calendar.current.component(.year, from: Date())
//
//    // Navigation
//    @State private var showEditView = false
//    @State private var navigateToChangeGoal = false
//
//    // Data
//    @EnvironmentObject private var goalManager: GoalManager
//    @Environment(\.modelContext) private var modelContext
//
//    public init() {}
//
//    public var body: some View {
//        NavigationStack {
//            ZStack {
//                VStack(spacing: 22) {
//
//                    // MARK: - Calendar Card
//                    ZStack {
//                        RoundedRectangle(cornerRadius: 13)
//                            .fill(Color.black.opacity(0.3))
//                            .frame(width: 365, height: 266)
//                            .glassStyle()
//
//                        VStack(spacing: 10) {
//                            CalendarView(viewModel: viewModel, showPicker: $showPicker)
//                                .frame(width: 365, height: 166)
//                                .padding(.top, -33)
//
//                            VStack(spacing: 6) {
//                                Divider()
//                                    .frame(width: 320, height: 0.8)
//                                    .background(Color.white.opacity(0.2))
//                                    .padding(.top, -20)
//
//                                if let skillName = goalManager.currentGoal?.skillName {
//                                    textBoldWhite(title: skillName, size: 16)
//                                        .frame(maxWidth: .infinity, alignment: .leading)
//                                        .padding(.leading, 40)
//                                        .padding(.top, -12)
//                                }
//
//                                StreakSectionView(goalManager: goalManager)
//                                    .padding(.top, 2)
//                            }
//                            .padding(.top, -10)
//                        }
//                        .padding(.vertical, 10)
//                    }
//
//                    // MARK: - Sections
//                    if let goal = goalManager.currentGoal {
//                        let progress = GoalProgressModel(goal: goal)
//                        if progress.isGoalCompleted || goal.isCompleted {
//                            wellDoneSection(goal: goal)
//                        } else {
//                            logButtonsSection
//                        }
//                    } else {
//                        logButtonsSectionDisabled
//                    }
//
//                    // MARK: - Freezes info
//                    VStack(spacing: 6) {
//                        if let currentGoal = goalManager.currentGoal {
//                            let maxFreezes = currentGoal.duration.maxFreezeDays()
//                            let usedFreezes = maxFreezes - currentGoal.freezeDaysRemaining
//                            textregularGray3(title: "\(usedFreezes) out of \(maxFreezes) Freezes used", size: 14)
//                                .frame(maxWidth: .infinity, alignment: .center)
//                              //  .id(currentGoal.id)
//                                .id(goalManager.currentGoal?.id)
//                        } else {
//                            textregularGray3(title: "0 out of 6 Freezes used", size: 14)
//                                .frame(maxWidth: .infinity, alignment: .center)
//                        }
//                    }
//                }
//
//                // MARK: - Month Picker Overlay
//                if showPicker {
//                    Color.black.opacity(0.25)
//                        .edgesIgnoringSafeArea(.all)
//                        .onTapGesture { withAnimation(.spring()) { showPicker = false } }
//
//                    VStack(spacing: 12) {
//                        Spacer().frame(height: 100)
//
//                        VStack(spacing: 12) {
//                            HStack {
//                                Text(DateFormatter().monthSymbols[tempMonth - 1] + " \(tempYear)")
//                                    .font(.headline)
//                                    .foregroundColor(.white)
//
//                                Spacer()
//
//                                Button("Today") {
//                                    let now = Date()
//                                    tempMonth = Calendar.current.component(.month, from: now)
//                                    tempYear = Calendar.current.component(.year, from: now)
//                                    viewModel.selectedMonth = tempMonth
//                                    viewModel.selectedYear = tempYear
//                                    viewModel.updateToSelectedMonthYear()
//                                }
//                                .font(.subheadline.weight(.semibold))
//                                .foregroundColor(.orange)
//                            }
//
//                            HStack(spacing: 10) {
//                                Picker(selection: $tempMonth, label: Text("")) {
//                                    ForEach(1...12, id: \.self) { i in
//                                        Text(DateFormatter().monthSymbols[i - 1]).tag(i)
//                                    }
//                                }
//
//                                Picker(selection: $tempYear, label: Text("")) {
//                                    ForEach(2000...2030, id: \.self) { y in
//                                        Text("\(y)").tag(y)
//                                    }
//                                }
//                            }
//                            .labelsHidden()
//                            .pickerStyle(.wheel)
//                            .frame(height: 120)
//                            .onChange(of: tempMonth) { _ in
//                                viewModel.selectedMonth = tempMonth
//                                viewModel.updateToSelectedMonthYear()
//                            }
//                            .onChange(of: tempYear) { _ in
//                                viewModel.selectedYear = tempYear
//                                viewModel.updateToSelectedMonthYear()
//                            }
//                        }
//                        .padding(14)
//                        .frame(width: min(UIScreen.main.bounds.width - 40, 360))
//                        .background(.ultraThinMaterial)
//                        .cornerRadius(14)
//                        .shadow(color: Color.black.opacity(0.25), radius: 10, x: 0, y: 6)
//
//                        Spacer()
//                    }
//                    .transition(.move(edge: .top).combined(with: .opacity))
//                    .zIndex(1)
//                }
//            }
//            .navigationTitle("Activity")
//            .toolbarTitleDisplayMode(.inlineLarge)
//            .toolbar {
//                ToolbarItem {
//                    NavigationLink(destination: CalendarFullView(viewModel: viewModel)) {
//                        Image(systemName: "calendar")
//                            .foregroundColor(.white)
//                            .imageScale(.large)
//                    }
//                }
//
//                ToolbarSpacer(.fixed)
//
//                ToolbarItem {
//                    NavigationLink(destination: ChangeLearningGoalView()) {
//                        Image(systemName: "pencil.and.outline")
//                            .foregroundColor(.white)
//                            .imageScale(.large)
//                    }
//                }
//            }
//            .navigationBarBackButtonHidden(true)
//        }
//        .onAppear {
//            goalManager.setModelContext(modelContext)
//            goalManager.enforceExpiryIfNeeded()
//            if goalManager.currentGoal == nil {
//                let tempGoal = GoalModel(skillName: "Swift", duration: .weekly)
//                goalManager.setCurrentGoal(tempGoal)
//            }
//        }
//        // ✅ تحديث مباشر عند تغيير الهدف
//        .onChange(of: goalManager.currentGoal?.id) { _ in
//            goalManager.refreshGoal()
//            DispatchQueue.main.async {
//                goalManager.objectWillChange.send()
//            }
//        }
//        
//        .preferredColorScheme(.dark)
//    }
//
//    // MARK: - Log Buttons
//    private var logButtonsSection: some View {
//        VStack(spacing: 14) {
//            Button {
//                if !goalManager.hasLoggedToday(), goalManager.currentGoal != nil {
//                    goalManager.markDateAsLearned(Date())
//                }
//            } label: {
//                ZStack {
//                    Circle()
//                        .fill(goalManager.hasLoggedToday() ? Color.gray.opacity(0.4) : Color.color)
//                        .frame(width: 274, height: 274)
//                    textBoldWhite(
//                        title: goalManager.hasLoggedToday() ? "Already Logged" : "Log as\nLearned",
//                        size: 34
//                    )
//                }
//            }
//            .buttonStyle(.plain)
//            .disabled(goalManager.hasLoggedToday())
//
//            Button {
//                if !goalManager.hasLoggedToday(),
//                   let goal = goalManager.currentGoal,
//                   goal.freezeDaysRemaining > 0 {
//                    goalManager.markDateAsFreezed(Date())
//                }
//            } label: {
//                ZStack {
//                    Rectangle()
//                        .fill(goalManager.hasLoggedToday() ? Color.gray.opacity(0.4) : Color.freez)
//                        .cornerRadius(26)
//                        .frame(width: 274, height: 48)
//                    textMediumWhite(
//                        title: goalManager.hasLoggedToday() ? "Already Logged" : "Log as Freezed",
//                        size: 18
//                    )
//                }
//            }
//            .buttonStyle(.plain)
//            .disabled(goalManager.hasLoggedToday())
//        }
//    }
//
//    private var logButtonsSectionDisabled: some View {
//        VStack(spacing: 14) {
//            ZStack {
//                Circle()
//                    .fill(Color.gray.opacity(0.3))
//                    .frame(width: 274, height: 274)
//                textBoldWhite(title: "Log as\nLearned", size: 34)
//                    .opacity(0.5)
//            }
//            ZStack {
//                Rectangle()
//                    .fill(Color.gray.opacity(0.3))
//                    .cornerRadius(26)
//                    .frame(width: 274, height: 48)
//                textMediumWhite(title: "Log as Freezed", size: 18)
//                    .opacity(0.5)
//            }
//        }
//        .disabled(true)
//    }
//
//    // MARK: - Well Done Section
//    private func wellDoneSection(goal: GoalModel) -> some View {
//        VStack(spacing: 22) {
//            Image(systemName: "hands.clap.fill")
//                .font(.system(size: 72, weight: .bold))
//                .foregroundColor(.orange)
//                .padding(.top, 20)
//
//            Text("Well Done! ")
//                .font(.system(size: 30, weight: .bold))
//                .foregroundColor(.white)
//
//            Text("You’ve successfully completed your learning goal.\nKeep up your growth journey!")
//                .font(.system(size: 16, weight: .medium))
//                .foregroundColor(.gray)
//                .multilineTextAlignment(.center)
//                .padding(.horizontal, 40)
//
//            Button {
//                navigateToChangeGoal = true
//            } label: {
//                Text("Set New Goal")
//                    .font(.headline)
//                    .frame(maxWidth: .infinity)
//                    .padding()
//                    .background(Color.orange)
//                    .cornerRadius(14)
//                    .foregroundColor(.white)
//            }
//            .padding(.horizontal, 50)
//            .padding(.top, 8)
//
//            Button {
//                let newGoal = GoalModel(
//                    skillName: goal.skillName,
//                    duration: goal.duration
//                )
//                goalManager.setCurrentGoal(newGoal)
//            } label: {
//                Text("Keep the same goal")
//                    .font(.system(size: 15, weight: .medium))
//                    .foregroundColor(.orange)
//                    .padding(.top, 4)
//            }
//
//            NavigationLink(destination: ChangeLearningGoalView(), isActive: $navigateToChangeGoal) {
//                EmptyView()
//            }
//        }
//        .transition(.opacity.combined(with: .move(edge: .bottom)))
//        .padding(.bottom, 30)
//    }
//}
//
//// MARK: - Streak Section View
//private struct StreakSectionView: View {
//    @ObservedObject var goalManager: GoalManager
//
//    var body: some View {
//        HStack(spacing: 20) {
//            ZStack {
//                Color.orange
//                    .frame(width: 160, height: 69)
//                    .cornerRadius(34)
//                    .opacity(0.4)
//
//                HStack(spacing: 8) {
//                    Image(systemName: "flame.fill")
//                    VStack(spacing: 2) {
//                        let streak = goalManager.currentGoal?.currentStreak ?? 0
//                        textregularWhite(title: "\(streak)", size: 20)
//                        textregularWhite(title: streak <= 1 ? "Day Learned" : "Days Learned", size: 12)
//                    }
//                }
//            }
//
//            ZStack {
//                Color.freez
//                    .frame(width: 160, height: 69)
//                    .cornerRadius(34)
//                    .opacity(0.4)
//
//                HStack(spacing: 8) {
//                    Image(systemName: "cube.fill")
//                    VStack(spacing: 2) {
//                        let maxFreezes = goalManager.currentGoal?.duration.maxFreezeDays() ?? 0
//                        let remaining = goalManager.currentGoal?.freezeDaysRemaining ?? 0
//                        let used = maxFreezes - remaining
//                        textregularWhite(title: "\(used)", size: 20)
//                        textregularWhite(title: used <= 1 ? "Day Freezed" : "Days Freezed", size: 12)
//                    }
//                }
//            }
//        }
//    }
//}
//
//#Preview {
//    NavigationStack {
//        MainView()
//            .environmentObject(GoalManager.shared)
//            .preferredColorScheme(.dark)
//    }
//}


import SwiftUI
import Combine

public struct MainView: View {
    @StateObject private var calendarVM = CalendarViewModel()
    @StateObject private var mainVM = MainViewModel()

    @State private var showPicker = false
    @State private var tempMonth: Int = Calendar.current.component(.month, from: Date())
    @State private var tempYear: Int = Calendar.current.component(.year, from: Date())
    @State private var navigateToChangeGoal = false

    @Environment(\.modelContext) private var modelContext

    public init() {}

    public var body: some View {
        NavigationStack {
            ZStack {
                VStack(spacing: 22) {

                    // MARK: - Calendar Card
                    ZStack {
                        RoundedRectangle(cornerRadius: 13)
                            .fill(Color.black.opacity(0.3))
                            .frame(width: 365, height: 266)
                            .glassStyle()

                        VStack(spacing: 10) {
                            CalendarView(viewModel: calendarVM, showPicker: $showPicker)
                                .frame(width: 365, height: 166)
                                .padding(.top, -33)

                            VStack(spacing: 6) {
                                Divider()
                                    .frame(width: 320, height: 0.8)
                                    .background(Color.white.opacity(0.2))
                                    .padding(.top, -20)

                                textBoldWhite(title: mainVM.skillName, size: 16)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.leading, 40)
                                    .padding(.top, -12)

                                StreakSectionView(streak: mainVM.streak, freezeUsed: mainVM.freezeUsed)
                                    .padding(.top, 2)
                            }
                            .padding(.top, -10)
                        }
                        .padding(.vertical, 10)
                    }

                    // MARK: - Sections
                    if let goal = mainVM.currentGoal {
                        let progress = GoalProgressModel(goal: goal)
                        if progress.isGoalCompleted || goal.isCompleted {
                            wellDoneSection(goal: goal)
                        } else {
                            logButtonsSection
                        }
                    } else {
                        logButtonsSectionDisabled
                    }

                    // MARK: - Freezes info
                    VStack(spacing: 6) {
                        textregularGray3(title: mainVM.freezeText, size: 14)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .id(mainVM.currentGoal?.id)
                    }
                }

                // MARK: - Month Picker Overlay
                if showPicker {
                    Color.black.opacity(0.25)
                        .edgesIgnoringSafeArea(.all)
                        .onTapGesture { withAnimation(.spring()) { showPicker = false } }

                    VStack(spacing: 12) {
                        Spacer().frame(height: 100)

                        VStack(spacing: 12) {
                            HStack {
                                Text(DateFormatter().monthSymbols[tempMonth - 1] + " \(tempYear)")
                                    .font(.headline)
                                    .foregroundColor(.white)

                                Spacer()

                                Button("Today") {
                                    let now = Date()
                                    tempMonth = Calendar.current.component(.month, from: now)
                                    tempYear = Calendar.current.component(.year, from: now)
                                    calendarVM.selectedMonth = tempMonth
                                    calendarVM.selectedYear = tempYear
                                    calendarVM.updateToSelectedMonthYear()
                                }
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(.orange)
                            }

                            HStack(spacing: 10) {
                                Picker(selection: $tempMonth, label: Text("")) {
                                    ForEach(1...12, id: \.self) { i in
                                        Text(DateFormatter().monthSymbols[i - 1]).tag(i)
                                    }
                                }

                                Picker(selection: $tempYear, label: Text("")) {
                                    ForEach(2000...2030, id: \.self) { y in
                                        Text("\(y)").tag(y)
                                    }
                                }
                            }
                            .labelsHidden()
                            .pickerStyle(.wheel)
                            .frame(height: 120)
                            .onChange(of: tempMonth) { _ in
                                calendarVM.selectedMonth = tempMonth
                                calendarVM.updateToSelectedMonthYear()
                            }
                            .onChange(of: tempYear) { _ in
                                calendarVM.selectedYear = tempYear
                                calendarVM.updateToSelectedMonthYear()
                            }
                        }
                        .padding(14)
                        .frame(width: min(UIScreen.main.bounds.width - 40, 360))
                        .background(.ultraThinMaterial)
                        .cornerRadius(14)
                        .shadow(color: Color.black.opacity(0.25), radius: 10, x: 0, y: 6)

                        Spacer()
                    }
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(1)
                }
            }
            .navigationTitle("Activity")
            .toolbarTitleDisplayMode(.inlineLarge)
            .toolbar {
                ToolbarItem {
                    NavigationLink(destination: CalendarFullView(viewModel: calendarVM)) {
                        Image(systemName: "calendar")
                            .foregroundColor(.white)
                            .imageScale(.large)
                    }
                }

                ToolbarSpacer(.fixed)

                ToolbarItem {
                    NavigationLink(destination: ChangeLearningGoalView()) {
                        Image(systemName: "pencil.and.outline")
                            .foregroundColor(.white)
                            .imageScale(.large)
                    }
                }
            }
            .navigationBarBackButtonHidden(true)
        }
        .onAppear {
            mainVM.setup(with: modelContext)
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Log Buttons
    private var logButtonsSection: some View {
        VStack(spacing: 14) {
            Button {
                mainVM.logAsLearned()
            } label: {
                ZStack {
                    Circle()
                        .fill(Color.color)
                        .frame(width: 274, height: 274)
                    textBoldWhite(title: "Log as\nLearned", size: 34)
                }
            }
            .buttonStyle(.plain)

            Button {
                mainVM.logAsFreezed()
            } label: {
                ZStack {
                    Rectangle()
                        .fill(Color.freez)
                        .cornerRadius(26)
                        .frame(width: 274, height: 48)
                    textMediumWhite(title: "Log as Freezed", size: 18)
                }
            }
            .buttonStyle(.plain)
        }
    }

    private var logButtonsSectionDisabled: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 274, height: 274)
                textBoldWhite(title: "Log as\nLearned", size: 34)
                    .opacity(0.5)
            }
            ZStack {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .cornerRadius(26)
                    .frame(width: 274, height: 48)
                textMediumWhite(title: "Log as Freezed", size: 18)
                    .opacity(0.5)
            }
        }
        .disabled(true)
    }

    // MARK: - Well Done Section
    private func wellDoneSection(goal: GoalModel) -> some View {
        VStack(spacing: 22) {
            Image(systemName: "hands.clap.fill")
                .font(.system(size: 72, weight: .bold))
                .foregroundColor(.orange)
                .padding(.top, 20)

            Text("Well Done! ")
                .font(.system(size: 30, weight: .bold))
                .foregroundColor(.white)

            Text("You’ve successfully completed your learning goal.\nKeep up your growth journey!")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Button {
                navigateToChangeGoal = true
            } label: {
                Text("Set New Goal")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .cornerRadius(14)
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 50)
            .padding(.top, 8)

            Button {
                mainVM.setSameGoal()
            } label: {
                Text("Keep the same goal")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.orange)
                    .padding(.top, 4)
            }

            NavigationLink(destination: ChangeLearningGoalView(), isActive: $navigateToChangeGoal) {
                EmptyView()
            }
        }
        .transition(.opacity.combined(with: .move(edge: .bottom)))
        .padding(.bottom, 30)
    }
}

// MARK: - Streak Section View
private struct StreakSectionView: View {
    let streak: Int
    let freezeUsed: Int

    var body: some View {
        HStack(spacing: 20) {
            ZStack {
                Color.orange
                    .frame(width: 160, height: 69)
                    .cornerRadius(34)
                    .opacity(0.4)

                HStack(spacing: 8) {
                    Image(systemName: "flame.fill")
                    VStack(spacing: 2) {
                        textregularWhite(title: "\(streak)", size: 20)
                        textregularWhite(title: streak <= 1 ? "Day Learned" : "Days Learned", size: 12)
                    }
                }
            }

            ZStack {
                Color.freez
                    .frame(width: 160, height: 69)
                    .cornerRadius(34)
                    .opacity(0.4)

                HStack(spacing: 8) {
                    Image(systemName: "cube.fill")
                    VStack(spacing: 2) {
                        textregularWhite(title: "\(freezeUsed)", size: 20)
                        textregularWhite(title: freezeUsed <= 1 ? "Day Freezed" : "Days Freezed", size: 12)
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        MainView()
            .preferredColorScheme(.dark)
    }
}
