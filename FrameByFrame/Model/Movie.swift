//
//  Movie.swift
//  FrameByFrame
//
//  Created by Sparsh Paliwal on 10/12/25.
//

import AVKit
import SwiftUI

/// A type-safe wrapper for video files that conforms to Transferable protocol
/// This allows SwiftUI to automatically handle video import/export operations
struct Movie: Transferable {
    let url: URL

    /// Defines how this type can be transferred (imported/exported)
    /// This is the key to type safety - we tell Swift exactly how to handle video files
    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(contentType: .movie) { movie in
            // EXPORTING: How to send this movie to any sender if they ask for it. We just give it's URL.
            SentTransferredFile(movie.url)
        } importing: { received in
            // IMPORTING: How to receive a movie into the app from PhotosPicker

            // Create a file path, URL.documentDirectory, gives URL for our app's sandbox
            let copy = URL.documentsDirectory.appending(path: "movie.mp4")

            // If a file already exists at this path, remove it first
            if FileManager.default.fileExists(atPath: copy.path()) {
                try FileManager.default.removeItem(at: copy)
            }
            
            // Copy the received file from temporary location to our documents directory. received.file is a temporary URL that will be deleted by the system
            try FileManager.default.copyItem(at: received.file, to: copy)

            // Return a new Movie instance with our permanent URL
            return Self.init(url: copy)
        }
    }
}
