import SwiftUI

struct VesselLibraryView: View {
    @Environment(BakingModel.self) private var model
    @State private var showAdd = false

    var body: some View {
        NavigationStack {
            Group {
                if model.vessels.isEmpty {
                    ContentUnavailableView {
                        Label("내 용기를 저장해보세요", systemImage: "mug")
                    } description: {
                        Text("한 번 입력한 치수로 다음 베이킹도 간편하게 계량해요.")
                    } actions: {
                        Button("용기 추가") { showAdd = true }.buttonStyle(.borderedProminent)
                    }
                } else {
                    List {
                        ForEach(model.vessels) { vessel in
                            NavigationLink(value: vessel) {
                                HStack(spacing: 14) {
                                    Image("VesselMug").frame(width: 40, height: 48)
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text(vessel.name).font(Theme.font(17, weight: .bold))
                                        Text("\(vessel.capacity.mlText) ml · \(vessel.shape.title)\(vessel.isExample ? " · 예시" : "")")
                                            .font(Theme.font(12)).foregroundStyle(Theme.muted)
                                    }
                                }.padding(.vertical, 8)
                            }.listRowBackground(Theme.paper)
                        }.onDelete(perform: model.deleteVessels)
                    }.scrollContentBackground(.hidden)
                }
            }
            .background(Theme.cream).foregroundStyle(Theme.ink)
            .navigationTitle("내 용기")
            .navigationDestination(for: Vessel.self) { PourGuidanceView(vessel: $0) }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("용기 추가", systemImage: "plus") { showAdd = true }
                }
            }
            .sheet(isPresented: $showAdd) {
                VesselEditorSheet(vessel: Vessel(name: "새 용기", width: 8, depth: 8, height: 10),
                                  title: "새 용기") { model.save($0) }
            }
            .tint(Theme.sage)
        }
    }
}

struct MeasurementHistoryView: View {
    @Environment(BakingModel.self) private var model
    var body: some View {
        NavigationStack {
            Group {
                if model.records.isEmpty {
                    ContentUnavailableView("아직 계량 기록이 없어요", systemImage: "book.closed",
                                           description: Text("계량을 완료하면 용량과 높이가 여기에 저장돼요."))
                } else {
                    List {
                        ForEach(model.records) { record in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text(record.vessel.name + (record.vessel.isExample ? " · 예시" : ""))
                                        .font(Theme.font(16, weight: .bold))
                                    Spacer()
                                    Text("\(record.millilitres.mlText) ml")
                                        .font(Theme.font(20, weight: .bold)).foregroundStyle(Theme.sage)
                                }
                                Text("바닥에서 \(record.fillHeight.cmText) cm")
                                    .font(Theme.font(12)).foregroundStyle(Theme.muted)
                                Text(record.date, format: .dateTime.year().month().day().hour().minute())
                                    .font(Theme.font(11)).foregroundStyle(Theme.muted)
                            }.padding(.vertical, 8).listRowBackground(Theme.paper)
                        }.onDelete(perform: model.deleteRecords)
                    }.scrollContentBackground(.hidden)
                }
            }
            .background(Theme.cream).foregroundStyle(Theme.ink).navigationTitle("기록")
        }
    }
}
