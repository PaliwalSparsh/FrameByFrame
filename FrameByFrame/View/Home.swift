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
    enum LoadState {
        case unknown
        case loading
        // enum with associated values, a powerful Swift feature. Allows us to store an object along with an enum state.
        case loaded(Movie)
        case failed
    }

    @State private var selectedVideo: PhotosPickerItem?
    @State private var loadState = LoadState.unknown
    @State private var videoToPlay: Movie?

    var body: some View {
        NavigationStack {
            VStack {
                PhotosPicker("Select Video", selection: $selectedVideo, matching: .screenRecordings)
                    .photosPickerStyle(.inline)
                    .photosPickerAccessoryVisibility(.hidden)
            }
            .safeAreaInset(edge: .bottom) {
                VStack {
                    switch loadState {
                    case .unknown:
                        Text("Select a video to get started")
                            .foregroundStyle(.secondary)
                    case .loading:
                        VStack(spacing: 12) {
                            ProgressView()
                            Text("Importing video...")
                                .foregroundStyle(.secondary)
                        }

                    case .loaded(_):
                        VStack(spacing: 12) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 50))
                                .foregroundStyle(.green)
                            Text("Video imported successfully!")
                                .foregroundStyle(.secondary)
                        }

                    case .failed:
                        VStack(spacing: 12) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.system(size: 50))
                                .foregroundStyle(.red)
                            Text("Import failed. Please try again.")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .background(.ultraThinMaterial)
            }
            .onChange(of: selectedVideo) { _, _ in
                Task {
                    await loadSelectedVideo()
                }
            }
            .navigationDestination(item: $videoToPlay) { video in
                FBFPlayer(videoURL: video.url)
            }
        }
    }
    
    private func loadSelectedVideo() async {
        do {
            loadState = .loading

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
        }
    }
}

#Preview {
    Home()
}
