//
//  AdminPanelView.swift
//  HaruIsland
//

import SwiftUI

struct AdminPanelView: View {
    let rooms: [Room]
    let onClose: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.25)
                .ignoresSafeArea()
                .onTapGesture { onClose() }

            VStack(spacing: 0) {
                header
                Divider()
                    .overlay(Color("darkColor"))
                roomsList
            }
            .frame(width: 480)
            .background(Color(.background))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color("darkColor"), lineWidth: 4)
            )
        }
    }

    private var header: some View {
        HStack {
            Text("Admin Panel")
                .font(.mochiyPopOne(size: 22))
                .foregroundStyle(Color("darkColor"))
            Spacer()
            CornerButton(title: "X", action: onClose)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
    }

    private var roomsList: some View {
        ScrollView {
            VStack(spacing: 10) {
                if rooms.isEmpty {
                    Text("No rooms found")
                        .font(.yusei(size: 16))
                        .foregroundStyle(Color("darkColor").opacity(0.5))
                        .padding(.vertical, 32)
                } else {
                    ForEach(rooms, id: \.uuid) { room in
                        RoomCard(room: room)
                    }
                }
            }
            .padding(16)
        }
        .frame(maxHeight: 420)
    }
}

private struct RoomCard: View {
    let room: Room

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(room.name)
                    .font(.mochiyPopOne(size: 16))
                    .foregroundStyle(Color("darkColor"))
                Spacer()
                PlayerCountBadge(count: room.players.count)
            }

            if room.players.isEmpty {
                Text("No players in this room")
                    .font(.yusei(size: 14))
                    .foregroundStyle(Color("darkColor").opacity(0.45))
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(room.players, id: \.uuid) { player in
                        HStack(spacing: 6) {
                            Circle()
                                .fill(Color("darkColor").opacity(0.35))
                                .frame(width: 6, height: 6)
                            Text(player.name)
                                .font(.yusei(size: 15))
                                .foregroundStyle(Color("darkColor"))
                        }
                    }
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color("darkColor").opacity(0.25), lineWidth: 2)
        )
    }
}

private struct PlayerCountBadge: View {
    let count: Int

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(count > 0 ? Color.green : Color.gray)
                .frame(width: 7, height: 7)
            Text("\(count) player\(count == 1 ? "" : "s")")
                .font(.yusei(size: 13))
                .foregroundStyle(Color("darkColor"))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(white: 0.9))
        .clipShape(Capsule())
    }
}
