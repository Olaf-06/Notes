//
//  Note+CoreDataProperties.swift
//  Notes
//
//  Created by Anton Loginov on 02.04.2026.
//
//

public import Foundation
public import CoreData


public typealias NoteCoreDataPropertiesSet = NSSet

extension Note {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Note> {
        return NSFetchRequest<Note>(entityName: "Note")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var title: String?
    @NSManaged public var descriptin: String?
    @NSManaged public var date: Date?
    @NSManaged public var completed: Bool

}

extension Note : Identifiable {

}
