import SwiftUI
import SwiftData

struct ProjectsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \CozifyProject.createdDate, order: .reverse) private var projects: [CozifyProject]
    @EnvironmentObject var appState: AppState

    @State private var showNewProject = false
    @State private var newProjectName = ""
    @State private var newProjectStyle: CozyStyle?
    @State private var newProjectBudget = ""
    @State private var appearAnimation = false

    var body: some View {
        VStack(spacing: 0) {
            navBar

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    header

                    if projects.isEmpty {
                        emptyState
                    } else {
                        projectsList
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .sheet(isPresented: $showNewProject) {
            newProjectSheet
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.7)) {
                appearAnimation = true
            }
        }
    }

    // MARK: - Navigation

    private var navBar: some View {
        HStack {
            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    appState.currentScreen = .home
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .semibold))
                    Text("Home")
                        .font(CozyTheme.bodyFont(size: 16, weight: .medium))
                }
                .foregroundColor(CozyTheme.espresso)
            }

            Spacer()

            Button { showNewProject = true } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(CozyTheme.amberHearth)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 8) {
            Text("Home Projects")
                .font(CozyTheme.serifFont(size: 28, weight: .bold))
                .foregroundColor(CozyTheme.espresso)
            Text("organize rooms into whole-home makeovers")
                .font(CozyTheme.serifFont(size: 16))
                .foregroundColor(CozyTheme.walnutBrown.opacity(0.7))
                .italic()
        }
        .opacity(appearAnimation ? 1 : 0)
        .offset(y: appearAnimation ? 0 : 15)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [CozyTheme.honeyGold.opacity(0.2), Color.clear],
                            center: .center, startRadius: 5, endRadius: 50
                        )
                    )
                    .frame(width: 88, height: 88)

                Image(systemName: "house.lodge")
                    .font(.system(size: 36))
                    .foregroundColor(CozyTheme.amberHearth.opacity(0.6))
            }

            Text("No Projects Yet")
                .font(CozyTheme.serifFont(size: 17, weight: .semibold))
                .foregroundColor(CozyTheme.walnutBrown)

            Text("Create a project to group room\ntransformations together")
                .font(CozyTheme.bodyFont(size: 14))
                .foregroundColor(CozyTheme.warmStone)
                .multilineTextAlignment(.center)
                .lineSpacing(3)

            CozyButton(title: "New Project", icon: "plus") {
                showNewProject = true
            }
            .padding(.horizontal, 40)
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .padding(.horizontal, 24)
    }

    // MARK: - Projects List

    private var projectsList: some View {
        VStack(spacing: 14) {
            ForEach(projects) { project in
                projectCard(project)
            }
        }
        .padding(.horizontal, 24)
    }

    private func projectCard(_ project: CozifyProject) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(project.name)
                        .font(CozyTheme.serifFont(size: 20, weight: .bold))
                        .foregroundColor(CozyTheme.espresso)

                    Text(project.createdDate, style: .date)
                        .font(CozyTheme.bodyFont(size: 12))
                        .foregroundColor(CozyTheme.warmStone)
                }

                Spacer()

                if let style = project.style {
                    HStack(spacing: 5) {
                        Image(systemName: style.icon)
                            .font(.system(size: 12))
                        Text(style.name)
                            .font(CozyTheme.bodyFont(size: 12, weight: .semibold))
                    }
                    .foregroundColor(CozyTheme.amberHearth)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        Capsule()
                            .fill(CozyTheme.honeyGold.opacity(0.15))
                    )
                }
            }

            HStack(spacing: 20) {
                statBadge(icon: "door.left.hand.open", label: "\(project.roomCount) rooms")

                if let budget = project.budgetTotal {
                    statBadge(icon: "dollarsign.circle", label: "$\(Int(budget))")
                }
            }

            if !project.transformationIDs.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(project.transformationIDs.prefix(5), id: \.self) { tid in
                            if let result = appState.transformationHistory.first(where: { $0.id == tid }),
                               let img = result.transformedImage {
                                Image(uiImage: img)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 60, height: 60)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }
                }
            }

            HStack(spacing: 10) {
                Button {
                    addTransformationToProject(project)
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "plus")
                            .font(.system(size: 11, weight: .bold))
                        Text("Add Room")
                            .font(CozyTheme.bodyFont(size: 13, weight: .semibold))
                    }
                    .foregroundColor(CozyTheme.amberHearth)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(CozyTheme.honeyGold.opacity(0.12))
                    )
                }

                Spacer()

                Button {
                    deleteProject(project)
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 13))
                        .foregroundColor(CozyTheme.firesideClay.opacity(0.6))
                }
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(Color.white.opacity(0.75))
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .fill(CozyTheme.linenWhite.opacity(0.4))
                )
                .shadow(color: CozyTheme.walnutBrown.opacity(0.06), radius: 16, x: 0, y: 8)
        )
    }

    private func statBadge(icon: String, label: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 12))
            Text(label)
                .font(CozyTheme.bodyFont(size: 13, weight: .medium))
        }
        .foregroundColor(CozyTheme.walnutBrown)
    }

    // MARK: - New Project Sheet

    private var newProjectSheet: some View {
        NavigationStack {
            VStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Project Name")
                        .font(CozyTheme.serifFont(size: 16, weight: .semibold))
                        .foregroundColor(CozyTheme.espresso)

                    TextField("e.g. Living Room Refresh", text: $newProjectName)
                        .font(CozyTheme.bodyFont(size: 16))
                        .padding(14)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.white.opacity(0.7))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(CozyTheme.honeyGold.opacity(0.25), lineWidth: 1)
                                )
                        )
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Style (optional)")
                        .font(CozyTheme.serifFont(size: 16, weight: .semibold))
                        .foregroundColor(CozyTheme.espresso)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(CozyStyle.allStyles) { style in
                                let isSelected = newProjectStyle?.id == style.id
                                Button {
                                    newProjectStyle = isSelected ? nil : style
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: style.icon)
                                            .font(.system(size: 13))
                                        Text(style.name)
                                            .font(CozyTheme.bodyFont(size: 13, weight: .semibold))
                                    }
                                    .foregroundColor(isSelected ? .white : CozyTheme.espresso)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 9)
                                    .background(
                                        Capsule()
                                            .fill(isSelected
                                                  ? AnyShapeStyle(CozyTheme.amberGradient)
                                                  : AnyShapeStyle(Color.white.opacity(0.75)))
                                    )
                                }
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Budget (optional)")
                        .font(CozyTheme.serifFont(size: 16, weight: .semibold))
                        .foregroundColor(CozyTheme.espresso)

                    HStack(spacing: 8) {
                        Text("$")
                            .font(CozyTheme.serifFont(size: 20, weight: .bold))
                            .foregroundColor(CozyTheme.amberHearth)
                        TextField("500", text: $newProjectBudget)
                            .keyboardType(.numberPad)
                            .font(CozyTheme.bodyFont(size: 16))
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color.white.opacity(0.7))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(CozyTheme.honeyGold.opacity(0.25), lineWidth: 1)
                            )
                    )
                }

                Spacer()

                CozyButton(title: "Create Project", icon: "house.lodge.fill") {
                    createProject()
                }
                .disabled(newProjectName.trimmingCharacters(in: .whitespaces).isEmpty)
                .opacity(newProjectName.trimmingCharacters(in: .whitespaces).isEmpty ? 0.5 : 1)
            }
            .padding(24)
            .background(CozyTheme.backgroundGradient.ignoresSafeArea())
            .navigationTitle("New Project")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showNewProject = false } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(CozyTheme.warmStone)
                    }
                }
            }
        }
    }

    // MARK: - Actions

    private func createProject() {
        let project = CozifyProject(
            name: newProjectName.trimmingCharacters(in: .whitespaces),
            styleID: newProjectStyle?.id,
            budgetTotal: Double(newProjectBudget)
        )
        modelContext.insert(project)
        try? modelContext.save()

        newProjectName = ""
        newProjectStyle = nil
        newProjectBudget = ""
        showNewProject = false
    }

    private func addTransformationToProject(_ project: CozifyProject) {
        guard let latestTransformation = appState.transformationHistory.first else { return }
        if !project.transformationIDs.contains(latestTransformation.id) {
            project.transformationIDs.append(latestTransformation.id)
            try? modelContext.save()
        }
    }

    private func deleteProject(_ project: CozifyProject) {
        modelContext.delete(project)
        try? modelContext.save()
    }
}
