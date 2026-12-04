//
//  Review.swift
//  Scoopbook
//
//  Created by John Gallaugher on 11/23/26.
//

import Foundation
import CoreLocation
import FirebaseFirestore

// The two kinds of ice cream a review can be about. The raw value is what is stored in Firestore.
enum ServeType: String, Codable, CaseIterable, Identifiable {
    case hard = "Hard"
    case soft = "Soft Serve"
    case gelato = "Gelato"
    case froyo = "Frozen Yogurt"
    case custard = "Custard"
    case other = "Other"

    var id: String { rawValue }
}

// One Review = one "document" in the Firestore collection named "reviews".
// A review and the ice cream shop it is about are the same record.
// Codable: Swift can convert a Review to and from the fields Firestore stores.
// Identifiable: ForEach can tell reviews apart using id.
struct Review: Codable, Identifiable {
    @DocumentID var id: String? // Firestore fills this in with the document's name. It is nil until the review is saved.
    var userID = "" // the Firebase uid of the user who wrote this review. Each user only sees their own reviews
    var flavor = "" // for example "Mint Chocolate Chip"
    var shopName = "" // for example "Toscanini's"
    var serveType = ServeType.hard
    var date = Date() // the day of the visit. ListView sorts by this
    var rating = 0.0 // 0.5 to 5 stars, in steps of half a star. 0 = not rated yet
    var reviewText = ""
    var address = ""
    var latitude = 0.0
    var longitude = 0.0
    var imageURL = "" // the web address of the photo in Cloud Storage ("" = no photo yet)

    // The SF Symbol for star number 1...5: full, half, or empty, depending on the rating.
    func starImageName(for star: Int) -> String {
        if rating >= Double(star) {
            return "star.fill"
        } else if rating >= Double(star) - 0.5 {
            return "star.leadinghalf.filled"
        } else {
            return "star"
        }
    }

    // A computed property is not saved to Firestore. Only the stored properties above are.
    var coordinate: CLLocationCoordinate2D { // the type MapKit uses for a point on a map
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
