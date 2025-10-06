//
//  CoreDataManager.swift
//  The Great Courses Demo
//
//  Created by Sumit Gosai on 06/10/25.
//

import CoreData
import Foundation

class CoreDataManager {
    static let shared = CoreDataManager()
    private init() {}
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "The_Great_Courses_Demo")
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("CoreData failed to load: \(error.localizedDescription)")
            }
        }
        return container
    }()
    
    var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    func saveContext() {
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Failed to save context: \(error)")
            }
        }
    }
    
    func saveCourses(_ courses: [CourseItem]) {
        // Clear existing courses
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = NSFetchRequest(entityName: "CourseEntity")
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        try? context.execute(deleteRequest)
        
        // Save new courses
        for course in courses {
            let entity = CourseEntity(context: context)
            entity.productId = Int32(course.productId)
            entity.productName = course.productName
            entity.productShortDescription = course.productShortDescription
            entity.courseId = Int32(course.courseId)
        }
        
        saveContext()
    }
    
    func fetchSavedCourses() -> [CourseItem] {
        let fetchRequest: NSFetchRequest<CourseEntity> = CourseEntity.fetchRequest()
        
        do {
            let entities = try context.fetch(fetchRequest)
            return entities.map { entity in
                CourseItem(
                    productId: Int(entity.productId),
                    productName: entity.productName ?? "",
                    productShortDescription: entity.productShortDescription ?? "",
                    courseId: Int(entity.courseId)
                )
            }
        } catch {
            print("Failed to fetch courses: \(error)")
            return []
        }
    }
}
