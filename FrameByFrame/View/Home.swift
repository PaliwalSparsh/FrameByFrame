//
//  Home.swift
//  FrameByFrame
//
//  Created by Sparsh Paliwal on 10/9/25.
//

import PhotosUI
import SwiftUI

// MARK: - Home View

struct Home: View {
    enum LoadState: Equatable {
        case unknown
        case loading
        // enum with associated values, a powerful Swift feature. Allows us to store an object along with an enum state.
        case loaded(Movie)
        case failed
    }

    @State private var selectedVideo: PhotosPickerItem?
    @State private var loadState = LoadState.unknown
    @State private var videoToPlay: Movie?
    @State private var showError = false
    

    var body: some View {
        let showGhostLoading =  loadState != .unknown && loadState != .failed

        let showPhotoPicker = loadState == .unknown
        
        NavigationStack {
            ZStack {
                PhotosPicker("Select Video", selection: $selectedVideo, matching: .screenRecordings)
                    .photosPickerDisabledCapabilities(.selectionActions)
                    .photosPickerStyle(.inline)
                    .opacity(showPhotoPicker ? 1 : 0)
                    .scaleEffect(showPhotoPicker ? 1 : 1.2)
                    .animation(.easeOut(duration: 0.2) , value: showPhotoPicker)

                PlayerGhostLoadingView()
                    .opacity(showGhostLoading ? 1 : 0)
                    .scaleEffect(showGhostLoading ? 1 : 1.2)
                    .animation(.easeOut(duration: 0.2) , value: showGhostLoading)
                
                if let videoToPlay = videoToPlay {
                    FBFPlayer(videoURL: videoToPlay.url)
                }
            }
            .ignoresSafeArea()
            .alert("Video loading failed!", isPresented: $showError, actions: {})
            .onChange(of: selectedVideo) { _, _ in
                loadState = .loading
                Task {
                    await loadSelectedVideo()
                }
            }
            .onAppear {
                selectedVideo = nil
            }
            .toolbar {
                if selectedVideo != nil {
                    Button {
                        selectedVideo = nil
                        loadState = .unknown
                    } label: {
                        Image(systemName: "arrow.2.circlepath.circle")
                    }
                }
            }
        }
    }

    private func loadSelectedVideo() async {
        do {
            // Use loadTransferable with our custom Movie type (this is better than loading raw data using Data.self). Our movie Transferable protocol handles all the file operations for us.
            if let movie = try await selectedVideo?.loadTransferable(type: Movie.self) {
                loadState = .loaded(movie)
                videoToPlay = movie
            } else {
                // loadTransferable returned nil - this shouldn't happen but handle it
                loadState = .failed
            }
        } catch {
            print("Error loading video: \(error.localizedDescription)")
            loadState = .failed
            showError = true
        }
    }
}

struct PlayerGhostLoadingView: View {
    @State private var startPoint = UnitPoint(x: -1, y: 0.5)
    @State private var endPoint = UnitPoint(x: 0, y: 0.5)

    var body: some View {
        ConcentricRectangle()
            .fill(.black)
            .overlay {
                VStack{
                    Spacer()
                    RoundedRectangle(cornerRadius: 24)
                        .fill(.white.opacity(0.08))
                        .frame(height: 8)
                        .padding(.horizontal, 16)
                }
                .padding(.bottom, 80)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 32)
                    .fill(
                        LinearGradient(
                            colors: [
                                .clear,
                                .white.opacity(0.1),
                                .clear,
                            ],
                            startPoint: startPoint,
                            endPoint: endPoint
                        )
                    )
                    .blur(radius: 100)
                    .blendMode(.screen)
            }
            .onAppear {
                withAnimation(
                    .linear(duration: 2)
                        .repeatForever(autoreverses: false)
                ) {
                    startPoint = UnitPoint(x: 1, y: 0.5)
                    endPoint = UnitPoint(x: 2, y: 0.5)
                }
            }
    }
}

#Preview {
    Home()
}
