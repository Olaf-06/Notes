//
//  ModelError.swift
//  Notes
//
//  Created by Anton Loginov on 02.04.2026.
//

enum ModelError: Error {
    case failingCreatingNote
    case failingCreatingNotes
    case failingFetchingNotes
    case failingUpdatingNote
    case failingDeletingNote
    case failingDownloadingNote
}
