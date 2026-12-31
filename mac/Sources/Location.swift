import CoreLocation

/// Where the Mac is, once, for "Use my location". Asks for permission the first time. The numbers a failure carries
/// are the web's own (GeolocationPositionError): 1 not allowed, 2 unavailable, 3 timed out.
@MainActor
final class LocationFinder: NSObject, CLLocationManagerDelegate {
    typealias Answer = (Result<CLLocation, Failure>) -> Void
    struct Failure: Error { let code: Int }

    private let manager = CLLocationManager()
    private var waiting: [Answer] = []
    private var asking = false

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    func find(_ answer: @escaping Answer) {
        waiting.append(answer)
        proceed()
    }

    private func proceed() {
        guard !waiting.isEmpty else { return }
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .denied, .restricted:
            finish(.failure(Failure(code: 1)))
        default:
            guard !asking else { return }
            asking = true
            manager.requestLocation()
        }
    }

    private func finish(_ result: Result<CLLocation, Failure>) {
        asking = false
        let answers = waiting
        waiting = []
        for answer in answers { answer(result) }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in self.proceed() }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let last = locations.last else { return }
        Task { @MainActor in self.finish(.success(last)) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        let denied = (error as? CLError)?.code == .denied
        Task { @MainActor in self.finish(.failure(Failure(code: denied ? 1 : 2))) }
    }
}
