//
//  LocalNetworkMonitorTests.swift
//
//  Copyright © Kozinga. All rights reserved.
//

import Foundation
@testable import LocalNetworkMonitor
import Network
import Testing

// MARK: - LocalNetworkMonitor

@Suite("LocalNetworkMonitor")
@MainActor
struct LocalNetworkMonitorTests {

    // We don't drive `NWPathMonitor` synthetically here — that
    // machinery belongs to Apple and is already battle-tested. The
    // value of these tests is confirming our shim's contract:
    // optimistic default, idempotent start/stop, no crashes on the
    // lifecycle edges.

    @Test("Initial `isOnLocalNetwork` is optimistically `true`")
    func initialStateIsOptimisticTrue() {
        let monitor = LocalNetworkMonitor()
        #expect(monitor.isOnLocalNetwork)
    }

    @Test("`start()` then `stop()` runs cleanly without throwing")
    func startStopLifecycle() {
        let monitor = LocalNetworkMonitor()
        monitor.start()
        monitor.stop()
        // No assertion beyond "didn't crash" — the monitor must
        // survive a synchronous start/stop pair without leaking the
        // dispatch queue or the path monitor.
    }

    @Test("`start()` is idempotent — calling it twice is harmless")
    func startIsIdempotent() {
        let monitor = LocalNetworkMonitor()
        monitor.start()
        monitor.start()
        monitor.stop()
    }

    @Test("`stop()` is idempotent — calling it on an un-started monitor is harmless")
    func stopIsIdempotentEvenWithoutStart() {
        let monitor = LocalNetworkMonitor()
        monitor.stop()
        monitor.stop()
    }

    @Test("Starting again after `stop()` re-arms the monitor cleanly")
    func canStartAfterStop() {
        let monitor = LocalNetworkMonitor()
        monitor.start()
        monitor.stop()
        monitor.start()
        monitor.stop()
    }

    @Test("Each `start()` after `stop()` uses a fresh `NWPathMonitor`")
    func restartBuildsFreshPathMonitor() {
        // `NWPathMonitor` can't be restarted once cancelled, so reusing
        // the stopped instance would silently deliver no more updates.
        let factory = PathMonitorFactorySpy()
        let monitor = LocalNetworkMonitor(makePathMonitor: { factory.make() })

        monitor.start()
        monitor.start()  // idempotent — must not build a second monitor
        #expect(factory.created.count == 1)

        monitor.stop()
        monitor.start()
        #expect(factory.created.count == 2)
        #expect(factory.created[0] !== factory.created[1])

        monitor.stop()
    }
}

// MARK: - PathMonitorFactorySpy

/// Records every `NWPathMonitor` the monitor under test asks for.
@MainActor
private final class PathMonitorFactorySpy {

    private(set) var created: [NWPathMonitor] = []

    func make() -> NWPathMonitor {
        let pathMonitor = NWPathMonitor()
        created.append(pathMonitor)
        return pathMonitor
    }
}
