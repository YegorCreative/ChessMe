import SwiftUI

struct AcademyPathwayView: View {
    @EnvironmentObject private var progress: AcademyProgressStore
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    private let pathways = [LessonCatalog.learnThePieces, LessonCatalog.howToStart]

    var body: some View {
        ZStack {
            TableAtmosphere()

            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("ChessAcademy")
                            .font(.largeTitle.weight(.semibold))
                        Text("One idea. One board. One success.")
                            .font(.title3)
                            .chessSupportingText()
                    }

                    ForEach(pathways, id: \.title) { pathway in
                        VStack(alignment: .leading, spacing: 10) {
                            Text(pathway.title)
                                .font(.headline)
                            Text(progressLabel(for: pathway))
                                .font(.subheadline)
                                .chessSupportingText()

                            VStack(spacing: 10) {
                                ForEach(Array(pathway.lessons.enumerated()), id: \.element.id) { index, lesson in
                                    lessonRow(index: index + 1, lesson: lesson)
                                }
                            }
                        }
                    }
                }
                .padding(24)
                .frame(maxWidth: horizontalSizeClass == .regular ? 640 : 560)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .chessNavigationStyle()
    }

    @ViewBuilder
    private func lessonRow(index: Int, lesson: ChessLesson) -> some View {
        if lesson.isAuthored {
            NavigationLink(destination: AcademyLessonView(lesson: lesson)) {
                lessonCard(index: index, lesson: lesson)
            }
            .buttonStyle(.plain)
        } else {
            lessonCard(index: index, lesson: lesson)
                .opacity(0.62)
                .accessibilityLabel("\(index). \(lesson.title). Coming next.")
        }
    }

    private func lessonCard(index: Int, lesson: ChessLesson) -> some View {
        HStack(spacing: 14) {
            Text("\(index)")
                .font(.headline.monospacedDigit())
                .chessSupportingText()
                .frame(width: 28, alignment: .trailing)

            VStack(alignment: .leading, spacing: 3) {
                Text(lesson.title)
                    .font(.headline)
                    .chessPrimaryText()
                Text(lesson.isAuthored ? lesson.summary : "Coming next")
                    .font(.subheadline)
                    .chessSupportingText()
            }

            Spacer(minLength: 8)

            if progress.isCompleted(lesson.id) {
                Image(systemName: "checkmark")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(ChessTheme.accent)
                    .accessibilityLabel("Completed")
            } else if lesson.isAuthored {
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .chessSupportingText()
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .chessGlassInteractive(cornerRadius: 20)
        .accessibilityElement(children: .combine)
    }

    private func progressLabel(for pathway: AcademyPathway) -> String {
        let completion = progress.pathwayCompletion(in: pathway)
        return "\(completion.completed) of \(completion.total) ideas"
    }
}
