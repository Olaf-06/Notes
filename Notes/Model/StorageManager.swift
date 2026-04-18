//
//  StorageManager.swift
//  Notes
//
//  Created by Anton Loginov on 30.03.2026.
//

import UIKit
import CoreData
import os

final class StorageManager {
    
    static let shared = StorageManager()
    
    private let logger = Logger()
    
    private init(){}
    
    private var appDelegate: AppDelegate {
        UIApplication.shared.delegate as! AppDelegate
    }
    
    private var context: NSManagedObjectContext {
        appDelegate.persistentContainer.viewContext
    }
    
    private var bgContext: NSManagedObjectContext {
        appDelegate.backgroundContext
    }
    
    func createNotes(notes: [NoteUrlSessionEntity], completion: @escaping (Result<Void, ModelError>) -> Void) {
        bgContext.perform { [weak self] in
            
            guard let self = self else { return }
            
            do {
                for item in notes {
                    let note = Note(context: self.bgContext)
                    note.id = UUID()
                    note.date = Date()
                    note.completed = item.completed
                    note.descriptin = ""
                    note.title = item.todo
                }
                
                try self.bgContext.save()
                
                DispatchQueue.main.async {
                    completion(.success(()))
                }
            } catch {
                self.logger.error("Can't create Note entity")
                DispatchQueue.main.async {
                    completion(.failure(.failingCreatingNotes))
                }
                return
            }
        }
    }
    
    func createNote(title: String, description: String, completion: @escaping (Result<Void, ModelError>) -> Void) {
        bgContext.perform { [weak self] in
            
            guard let self = self else { return }
            
            do {
                let note = Note(context: self.bgContext)
                
                note.id = UUID()
                note.date = Date()
                note.completed = false
                note.descriptin = description
                note.title = title
                
                try self.bgContext.save()
                
                DispatchQueue.main.async {
                    completion(.success(()))
                }
            } catch {
                self.logger.error("Can't create Note entity")
                DispatchQueue.main.async {
                    completion(.failure(.failingCreatingNote))
                }
                return
            }
        }
    }
    
    func fetchNotes(completion: @escaping (Result<[Note], ModelError>) -> Void){
        bgContext.perform { [weak self] in
            
            guard let self = self else { return }
            
            let request: NSFetchRequest<Note> = Note.fetchRequest()
            
            guard let notes = try? self.bgContext.fetch(request) else {
                self.logger.error("Can't fetch Notes")
                DispatchQueue.main.async {
                    completion(.failure(.failingFetchingNotes))
                }
                return
            }
            
            let ids = notes.map { $0.objectID }
            
            DispatchQueue.main.async {
                let notes = ids.compactMap { self.context.object(with: $0) as? Note }
                completion(.success(notes))
            }
        }
    }
    
    func updateNote(with id: String,
                    isCompleted: Bool? = nil,
                    title: String? = nil,
                    description: String? = nil,
                    completion: @escaping (Result<Void, ModelError>) -> Void) {
        
        bgContext.perform { [weak self] in
            guard let self = self else { return }
            
            let request: NSFetchRequest<Note> = Note.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
            
            do {
                let note = try self.bgContext.fetch(request).first
                if let isCompleted = isCompleted {
                    note?.completed = isCompleted
                }
                if let title = title {
                    note?.title = title
                }
                if let description = description {
                    note?.descriptin = description
                }
                try self.bgContext.save()
                
                DispatchQueue.main.async {
                    completion(.success(()))
                }
                
            } catch {
                self.logger.error("Can't update Note with id: \(id)")
                DispatchQueue.main.async {
                    completion(.failure(.failingUpdatingNote))
                }
                return
            }
        }
    }
    
    func deleteNote(with id: String, completion: @escaping (Result<Void, ModelError>) -> Void) {
        bgContext.perform { [weak self] in
            guard let self = self else { return }
            do {
                let request: NSFetchRequest<Note> = Note.fetchRequest()
                request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
                if let note = try self.bgContext.fetch(request).first {
                    self.bgContext.delete(note)
                }
                
                try self.bgContext.save()
                
                DispatchQueue.main.async {
                    completion(.success(()))
                }
                
            } catch {
                self.logger.error("Can't delete Note with id: \(id)")
                DispatchQueue.main.async() {
                    completion(.failure(.failingDeletingNote))
                }
                return
            }
        }
    }
    
    func createNotesFetcher() -> NSFetchedResultsController<Note> {
        let request: NSFetchRequest<Note> = Note.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Note.date, ascending: false)]
        
        if let entity = NSEntityDescription.entity(forEntityName: "Note", in: context) {
                request.entity = entity
            } else {
                fatalError("Ошибка: Сущность 'Note' не найдена в модели данных!")
            }
        
        return NSFetchedResultsController(
            fetchRequest: request,
            managedObjectContext: context,
            sectionNameKeyPath: nil,
            cacheName: nil
        )
    }
}
