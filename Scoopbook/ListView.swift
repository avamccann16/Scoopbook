//
//  ListView.swift
//  Scoopbook
//
//  Created by Ava McCann on 12/1/26.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

// ListView is the screen a signed-in user sees: the badge, a Log Out button, and every review.
struct ListView: View {
    // Fills the array with every document in "reviews" and keeps it up to date:
    // when ANY user on ANY device adds, changes, or deletes a review, this list changes by itself.
    // Only the signed-in user's reviews, so they are all still there after logging out and back in.
    @FirestoreQuery(collectionPath: "reviews", predicates: [.whereField("userID", isEqualTo: Auth.auth().currentUser?.uid ?? "")]) private var reviews: [Review]
    @State private var sheetIsPresented = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(reviews.sorted { $0.date > $1.date }) { review in // newest first
                    NavigationLink {
                        DetailView(review: review) // tap a row → edit that review
                    } label: {
                        VStack(alignment: .leading) {
                            Text(review.flavor)
                                .font(.title2)
                            Text("\(review.shopName) · \(review.serveType.rawValue)")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Text(review.date, format: .dateTime.month().day().year())
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            HStack(spacing: 2) {
                                ForEach(1...5, id: \.self) { star in
                                    Image(systemName: review.starImageName(for: star))
                                        .foregroundStyle(.yellow)
                                }
                                Text(review.rating, format: .number.precision(.fractionLength(1)))
                                    .foregroundStyle(.secondary)
                                    .padding(.leading, 2)
                            }
                            .font(.caption)
                        }
                    }
                    .swipeActions {
                        Button("Delete", systemImage: "trash", role: .destructive) {
                            deleteData(review)
                        }
                    }
                }
            }
            .listStyle(.plain)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) { // the top center of the bar
                    Image("ScoopHome")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 80)
                }
                ToolbarItem(placement: .topBarTrailing) { // the top right of the bar
                    Button("Log Out") {
                        signOut()
                    }
                }
                ToolbarItem(placement: .bottomBar) {
                    Button("Add Review", systemImage: "plus") {
                        sheetIsPresented = true
                    }
                }
            }
            .sheet(isPresented: $sheetIsPresented) {
                NavigationStack { // a sheet needs its own NavigationStack or its toolbar won't show
                    DetailView(review: Review()) // a brand-new, blank review
                }
            }
        }
    }

    func deleteData(_ review: Review) {
        guard let id = review.id else {
            print("😡 ERROR: Tried to delete a review that has no id.")
            return
        }
        Task {
            do {
                try await Firestore.firestore().collection("reviews").document(id).delete()
            } catch {
                print("😡 ERROR: Could not delete \(review.flavor). \(error.localizedDescription)")
            }
        }
    }

    func signOut() {
        do {
            try Auth.auth().signOut() // ContentView hears this and switches back to LoginView by itself
        } catch {
            print("😡 ERROR: Could not sign out. \(error.localizedDescription)")
        }
    }
}

#Preview {
    ListView()
}
