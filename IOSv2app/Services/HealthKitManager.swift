//
//  HealthKitManager.swift
//  IOSv2app
//
//  HealthKit integration for tracking writing as wellness activity
//

import Foundation
import HealthKit

/// Manages HealthKit integration for tracking writing as a wellness activity
@MainActor
@Observable
class HealthKitManager {
    
    var isAuthorized = false
    var authorizationStatus: HKAuthorizationStatus = .notDetermined
    
    private let healthStore = HKHealthStore()
    
    // Define the types we want to read and write
    private let typesToShare: Set<HKSampleType> = {
        guard let mindfulSessionType = HKObjectType.categoryType(forIdentifier: .mindfulSession) else {
            return []
        }
        return [mindfulSessionType]
    }()
    
    private let typesToRead: Set<HKObjectType> = {
        var types: Set<HKObjectType> = []
        
        // Read mindful session data
        if let mindfulSessionType = HKObjectType.categoryType(forIdentifier: .mindfulSession) {
            types.insert(mindfulSessionType)
        }
        
        return types
    }()
    
    /// Check if HealthKit is available on this device
    var isHealthKitAvailable: Bool {
        return HKHealthStore.isHealthDataAvailable()
    }
    
    /// Request HealthKit authorization
    func requestAuthorization() async {
        guard isHealthKitAvailable else {
            print("HealthKit is not available on this device")
            return
        }
        
        do {
            try await healthStore.requestAuthorization(
                toShare: typesToShare,
                read: typesToRead
            )
            
            await checkAuthorizationStatus()
        } catch {
            print("HealthKit authorization error: \(error.localizedDescription)")
        }
    }
    
    /// Check current authorization status
    func checkAuthorizationStatus() async {
        guard isHealthKitAvailable else { return }
        
        guard let mindfulSessionType = HKObjectType.categoryType(forIdentifier: .mindfulSession) else {
            return
        }
        
        let status = healthStore.authorizationStatus(for: mindfulSessionType)
        authorizationStatus = status
        isAuthorized = (status == .sharingAuthorized)
    }
    
    /// Save a writing session to HealthKit as a mindful session
    func saveWritingSession(duration: TimeInterval, startDate: Date, endDate: Date) async throws {
        guard isHealthKitAvailable else {
            throw HealthKitError.notAvailable
        }
        
        guard let mindfulSessionType = HKObjectType.categoryType(forIdentifier: .mindfulSession) else {
            throw HealthKitError.invalidType
        }
        
        // Check authorization
        let status = healthStore.authorizationStatus(for: mindfulSessionType)
        guard status == .sharingAuthorized else {
            throw HealthKitError.notAuthorized
        }
        
        // Create a mindful session sample
        let mindfulSession = HKCategorySample(
            type: mindfulSessionType,
            value: HKCategoryValue.notApplicable.rawValue,
            start: startDate,
            end: endDate,
            metadata: [
                "activityName": "Writing Session",
                "app": "WriterMood"
            ]
        )
        
        // Save to HealthKit
        try await healthStore.save(mindfulSession)
    }
    
    /// Get writing sessions from HealthKit
    func getWritingSessions(startDate: Date, endDate: Date) async throws -> [HKCategorySample] {
        guard isHealthKitAvailable else {
            throw HealthKitError.notAvailable
        }
        
        guard let mindfulSessionType = HKObjectType.categoryType(forIdentifier: .mindfulSession) else {
            throw HealthKitError.invalidType
        }
        
        // Create a predicate for the date range
        let predicate = HKQuery.predicateForSamples(
            withStart: startDate,
            end: endDate,
            options: .strictStartDate
        )
        
        // For async/await, we'll use a continuation
        return try await withCheckedThrowingContinuation { continuation in
            // Create a query with completion handler
            let query = HKSampleQuery(
                sampleType: mindfulSessionType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)]
            ) { (query: HKSampleQuery, samples: [HKSample]?, error: Error?) in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                let mindfulSessions = samples as? [HKCategorySample] ?? []
                continuation.resume(returning: mindfulSessions)
            }
            
            healthStore.execute(query)
        }
    }
    
    /// Calculate total writing time for a date range
    func getTotalWritingTime(startDate: Date, endDate: Date) async throws -> TimeInterval {
        let sessions = try await getWritingSessions(startDate: startDate, endDate: endDate)
        
        let totalDuration = sessions.reduce(0.0) { total, session in
            total + session.endDate.timeIntervalSince(session.startDate)
        }
        
        return totalDuration
    }
}

// MARK: - HealthKit Errors

enum HealthKitError: LocalizedError {
    case notAvailable
    case notAuthorized
    case invalidType
    case saveFailed
    
    var errorDescription: String? {
        switch self {
        case .notAvailable:
            return "HealthKit is not available on this device"
        case .notAuthorized:
            return "HealthKit authorization is required"
        case .invalidType:
            return "Invalid HealthKit type"
        case .saveFailed:
            return "Failed to save to HealthKit"
        }
    }
}

