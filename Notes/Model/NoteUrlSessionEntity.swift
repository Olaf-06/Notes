//
//  NoteUrlSessionEntity.swift
//  Notes
//
//  Created by Anton Loginov on 31.03.2026.
//

struct Todos: Decodable {
    var todos: [NoteUrlSessionEntity]
}

struct NoteUrlSessionEntity: Decodable {
    var id: Int
    var todo: String
    var completed: Bool
}
