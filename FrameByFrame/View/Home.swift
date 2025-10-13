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
        NavigationStack {
            ZStack {
                PhotosPicker("Select Video", selection: $selectedVideo, matching: .screenRecordings)
                    .photosPickerDisabledCapabilities(.selectionActions)
                    .photosPickerStyle(.inline)
                
                if loadState != .unknown && loadState != .failed {
                    ZStack {
                        Rectangle().fill(.ultraThinMaterial)
                        ProgressView("Loading Data...")
                            .progressViewStyle(.circular)
                    }

                }
            }
            .ignoresSafeArea()
            .alert("Video loading failed!", isPresented: $showError, actions: {})
            .onChange(of: selectedVideo) { _, _ in
                Task {
                    await loadSelectedVideo()
                }
            }
            .navigationDestination(item: $videoToPlay) { video in
                FBFPlayer(videoURL: video.url)
            }
            .onAppear {
                selectedVideo = nil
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
            showError = true
        }
    }
}

#Preview {
    Home()
}
