//
//  MainViewModel.swift
//  Notes
//
//  Created by Anton Loginov on 31.03.2026.
//

import Foundation
import CoreData

class MainViewModel: NSObject {
    
    private let networkManager = NetworkManager()
    private let storage = StorageManager.shared
    
    var onDataUpdated: (() -> Void)?
    var onError: ((ModelError) -> Void)?
    
    private lazy var fetchedResultsController: NSFetchedResultsController<Note> = {
        let frc = storage.createNotesFetcher()
        frc.delegate = self
        return frc
    }()
    
    var notes: [Note] {
        fetchedResultsController.fetchedObjects ?? []
    }
    
    func loadData() {
        try? fetchedResultsController.performFetch()
        onDataUpdated?()
    }
    
    func countOfNotes() -> Int {
        fetchedResultsController.sections?.first?.numberOfObjects ?? 0
    }
    
    func firstFetchTodos() {
        
        if isFirstLaunch() {
            networkManager.getTopHeadlines(completion: { [weak self] networkResult in
                switch networkResult {
                    
                case .failure(let error):
                    self?.onError?(error)
                    
                case .success(let todos):
                    self?.storage.createNotes(notes: todos.todos, completion: { [weak self] storageResult in
                        
                        if case .failure(let error) = storageResult {
                            self?.onError?(error)
                        }
                    })
                    
                }
            })
        }
    }
    
    func deleteNote(with id: String) {
        storage.deleteNote(with: id, completion: { [weak self] result in
            if case .failure(let error) = result {
                self?.onError?(error)
            }
        })
    }
    
    func updateNote(with id: String, title: String? = nil, description: String? = nil, isCompleted: Bool? = nil) {
        storage.updateNote(with: id,
                           isCompleted: isCompleted,
                           title: title,
                           description: description,
                           completion: { [weak self] result in
            if case .failure(let error) = result {
                self?.onError?(error)
            }
        })
    }
    
    func createNote(title: String, description: String) {
        storage.createNote(title: title,
                           description: description,
                           completion: { [weak self] result in
            if case .failure(let error) = result {
                self?.onError?(error)
            }
        })
    }
    
    private func isFirstLaunch() -> Bool {
        let defaults = UserDefaults.standard
        let key = "hasLaunchedBefore"
        if defaults.bool(forKey: key) {
            return false
        } else {
            defaults.set(true, forKey: key)
            return true
        }
    }
}

extension MainViewModel: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<any NSFetchRequestResult>) {
        onDataUpdated?()
    }
}
