//
//  HomeModel.swift
//  GreatCourcesDemoApp
//

import Foundation

struct CourseResponse: Codable {
    let products: [CourseItem]
}

struct CourseItem: Codable, Identifiable {
    let productId: Int
    let productName: String
    let productShortDescription: String
    let courseId: Int

    enum CodingKeys: String, CodingKey {
        case productId = "product_id"
        case productName = "product_name"
        case productShortDescription = "product_short_description"
        case courseId = "course_id"
    }

    var id: Int { productId }

    var imageUrl: URL {
        URL(string: "https://secureimages.teach12.com/tgc/images/m2/wondrium/courses/\(courseId)/portrait/\(courseId).jpg")!
    }
}

