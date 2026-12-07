import Foundation
import SwiftUI

struct ContentView: View {
    @State private var selectedMode: GameMode = .classic
    @State private var activeState: GameState?
    @State private var showGame = false
    @State private var showGameOver = false
    @State private var showGarage = false
    @State private var showAchievements = false
    @State private var showSettings = false

    var body: some View {
        ZStack {
            MainMenuView(selectedMode: $selectedMode,
                         onStart: startGame,
                         onGarage: { showGarage = true },
                         onAchievements: { showAchievements = true },
                         onSettings: { showSettings = true })
        }
        .sheet(isPresented: $showGarage) { GarageView() }
        .sheet(isPresented: $showAchievements) { AchievementsView() }
        .sheet(isPresented: $showSettings) { SettingsView() }
        .fullScreenCover(isPresented: $showGame) {
            if let activeState {
                GameView(state: activeState, mode: selectedMode, onFinish: finishGame)
            }
        }
        .fullScreenCover(isPresented: $showGameOver) {
            if let activeState {
                GameOverView(state: activeState,
                             mode: selectedMode,
                             onRestart: startGame,
                             onMenu: returnToMenu)
            }
        }
        .statusBar(hidden: showGame || showGameOver)
    }

    private func startGame() {
        let state = GameState()
        activeState = state
        showGarage = false
        showAchievements = false
        showSettings = false
        showGameOver = false
        showGame = true
    }

    private func finishGame() {
        showGame = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            showGameOver = true
        }
    }

    private func returnToMenu() {
        showGameOver = false
        activeState = nil
    }
}
