//
//  DetailView.swift
//  Scoopbook
//
//  Created by John Gallaugher on 11/23/26.
//

import SwiftUI
import PhotosUI
import MapKit
import AudioToolbox
import FirebaseAuth
import FirebaseFirestore
import FirebaseStorage

struct DetailView: View {
    // NOT private, because ListView passes the review in: DetailView(review: review).
    // Review is a struct, so this screen gets its own COPY. Typing in the TextFields changes
    // only the copy. Nothing changes in Firestore until saveData() runs. That is why Cancel works.
    @State var review: Review
    @State private var selectedPhoto: PhotosPickerItem? // Part 5: the photo the user picked
    @State private var isUploading = false // Part 5: true while a photo is on its way to Cloud Storage
    @State private var cameraPosition: MapCameraPosition = .automatic // Part 6: the part of the world the map shows
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView { // with a map and a photo, the screen can be taller than the phone
            VStack(alignment: .leading) {
                Text("Flavor:")
                    .bold()
                TextField("flavor", text: $review.flavor)
                    .textFieldStyle(.roundedBorder)
                    .padding(.bottom)

                Text("Type:")
                    .bold()
                Picker("Type", selection: $review.serveType) { // a drop-down menu
                    ForEach(ServeType.allCases) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
                .pickerStyle(.menu)
                .padding(.bottom)

                DatePicker("Date:", selection: $review.date, displayedComponents: .date) // tap to open a calendar
                    .bold()
                    .padding(.bottom)

                // The shop comes from a place search, not from typing
                Text("Shop:")
                    .bold()
                HStack {
                    Text(review.shopName.isEmpty ? "none yet" : review.shopName)
                    Spacer()
                    PlaceSearchButton("Find") { place in
                        // This closure runs after the user picks a place. Copy what we need into the review.
                        review.shopName = place.name
                        review.address = place.address
                        review.latitude = place.latitude
                        review.longitude = place.longitude
                        showOnMap()
                    }
                    .buttonStyle(.glassProminent)
                }
                Text(review.address)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text("Rating:")
                    .bold()
                    .padding(.top)
                HStack {
                    ForEach(1...5, id: \.self) { star in
                        Image(systemName: review.starImageName(for: star))
                            .foregroundStyle(.yellow)
                            .overlay {
                                // Two invisible tap areas on top of each star: the left half gives a half star, the right half a whole star.
                                HStack(spacing: 0) {
                                    Color.clear
                                        .contentShape(.rect)
                                        .onTapGesture { review.rating = Double(star) - 0.5 }
                                    Color.clear
                                        .contentShape(.rect)
                                        .onTapGesture { review.rating = Double(star) }
                                }
                            }
                    }
                    Text(review.rating, format: .number.precision(.fractionLength(1)))
                        .padding(.leading, 4)
                }

                Text("Review:")
                    .bold()
                    .padding(.top)
                TextField("what did you think?", text: $review.reviewText, axis: .vertical)
                    .lineLimit(3...6)
                    .textFieldStyle(.roundedBorder)
                    .padding(.bottom)

                if review.latitude != 0.0 || review.longitude != 0.0 { // only show a map once we have a location
                    Map(position: $cameraPosition) {
                        Marker(review.shopName, coordinate: review.coordinate)
                    }
                    .frame(height: 200)
                    .clipShape(.rect(cornerRadius: 12))
                    .onAppear {
                        showOnMap()
                    }
                }

                // Part 5: the photo of the ice cream
                PhotosPicker("Choose Photo", selection: $selectedPhoto, matching: .images)
                    .buttonStyle(.glassProminent)
                    .padding(.top)

                if isUploading {
                    ProgressView("Uploading photo…")
                } else if let url = URL(string: review.imageURL) { // URL(string:) is nil when imageURL is ""
                    AsyncImage(url: url) { image in // downloads the image from the web, then shows it
                        image
                            .resizable()
                            .scaledToFit()
                    } placeholder: {
                        ProgressView() // shown while the image downloads
                    }
                    .frame(maxWidth: .infinity)
                    .clipShape(.rect(cornerRadius: 12))
                }
            }
            .font(.title2)
            .padding()
        }
        .navigationBarBackButtonHidden() // we supply our own Cancel and checkmark buttons
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(role: .cancel) {
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(role: .confirm) {
                    saveData()
                }
                .disabled(review.flavor.isEmpty || review.shopName.isEmpty || isUploading)
            }
        }
        .onChange(of: selectedPhoto) { // runs each time the user picks a photo
            saveImage()
        }
    }

    func saveData() {
        dismiss() // close the screen right away. Firestore saves the review in the background
        Task {
            do {
                guard let uid = Auth.auth().currentUser?.uid else {
                    print("😡 ERROR: Could not save \(review.flavor). No one is signed in.")
                    return
                }
                review.userID = uid // tag the review with its owner, so it comes back when this user logs in again
                let reviews = Firestore.firestore().collection("reviews")
                var document = reviews.document() // a new document with a new, random id (used for a new review)
                if let id = review.id {
                    document = reviews.document(id) // this review was saved before, so use its existing document
                }
                let data = try Firestore.Encoder().encode(review) // convert the Review struct into fields Firestore can store
                AudioServicesPlaySystemSound(1016) // a built-in "sent" sound. Change the number to try another
                try await document.setData(data) // send it to Firestore and wait for the server to confirm
            } catch {
                print("😡 ERROR: Could not save \(review.flavor). \(error.localizedDescription)")
            }
        }
    }

    // Part 5: upload the picked photo to Cloud Storage, then remember its web address in the review.
    // The address is saved to Firestore later, when the user taps the checkmark.
    func saveImage() {
        guard let selectedPhoto else {
            return // nothing was picked, which is normal, so no error message
        }
        isUploading = true
        Task {
            do {
                guard let data = try await selectedPhoto.loadTransferable(type: Data.self) else {
                    print("😡 ERROR: Could not read the selected photo.")
                    isUploading = false
                    return
                }
                // Each photo gets its own file name inside a "reviews" folder in Cloud Storage
                let photoReference = Storage.storage().reference().child("reviews/\(UUID().uuidString).jpg")
                let _ = try await photoReference.putDataAsync(data) // upload, and wait until it finishes
                let url = try await photoReference.downloadURL() // ask Storage for the photo's web address
                review.imageURL = url.absoluteString
            } catch {
                print("😡 ERROR: Could not upload the photo. \(error.localizedDescription)")
            }
            isUploading = false
        }
    }

    // Part 6: point the map at the shop, showing about 750 meters around it
    func showOnMap() {
        cameraPosition = .region(MKCoordinateRegion(center: review.coordinate, latitudinalMeters: 750, longitudinalMeters: 750))
    }
}

#Preview {
    NavigationStack {
        DetailView(review: Review(flavor: "Mint Chocolate Chip", shopName: "Toscanini's", rating: 4, reviewText: "Super minty.", address: "899 Main St, Cambridge, MA 02139", latitude: 42.3639, longitude: -71.1019))
    }
}

