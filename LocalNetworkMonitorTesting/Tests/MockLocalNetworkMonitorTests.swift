//
//  MockLocalNetworkMonitorTests.swift
//
//  Copyright © Kozinga. All rights reserved.
//

// Plain imports on purpose: this suite goes through the public API only.
import LocalNetworkMonitor
import LocalNetworkMonitorTesting
import Testing

// MARK: - MockLocalNetworkMonitor

@Suite("MockLocalNetworkMonitor")
@MainActor
struct MockLocalNetworkMonitorTests {

    @Test("Mock defaults to optimistic `isOnLocalNetwork=true`")
    func defaultsToOptimisticTrue() {
        let monitor = MockLocalNetworkMonitor()
        #expect(monitor.isOnLocalNetwork)
    }

    @Test("Mock honors a `false` seed at init time")
    func seedHonored() {
        let monitor = MockLocalNetworkMonitor(initialIsOnLocalNetwork: false)
        #expect(!monitor.isOnLocalNetwork)
    }

    @Test("Mock increments `startCallCount` once per `start` call")
    func startIncrementsCount() {
        let monitor = MockLocalNetworkMonitor()
        monitor.start()
        monitor.start()
        #expect(monitor.startCallCount == 2)
    }

    @Test("Mock increments `stopCallCount` once per `stop` call")
    func stopIncrementsCount() {
        let monitor = MockLocalNetworkMonitor()
        monitor.stop()
        monitor.stop()
        monitor.stop()
        #expect(monitor.stopCallCount == 3)
    }

    @Test("Setting `isOnLocalNetwork` to a new value fires the delegate exactly once")
    func setterFiresDelegateOnChange() {
        let monitor = MockLocalNetworkMonitor()
        let delegate = TestDelegate()
        monitor.delegate = delegate

        monitor.isOnLocalNetwork = false
        #expect(delegate.receivedValues == [false])

        monitor.isOnLocalNetwork = true
        #expect(delegate.receivedValues == [false, true])
    }

    @Test("Setting `isOnLocalNetwork` to the same value is a no-op for the delegate")
    func setterSkipsDelegateWhenUnchanged() {
        let monitor = MockLocalNetworkMonitor(initialIsOnLocalNetwork: false)
        let delegate = TestDelegate()
        monitor.delegate = delegate

        monitor.isOnLocalNetwork = false  // same as initial — no fire
        #expect(delegate.receivedValues.isEmpty)
    }

    @Test("Mock `reset` returns counters and value to defaults")
    func resetReturnsToDefaults() {
        let monitor = MockLocalNetworkMonitor(initialIsOnLocalNetwork: false)
        monitor.start()
        monitor.stop()
        monitor.reset()
        #expect(monitor.startCallCount == 0)
        #expect(monitor.stopCallCount == 0)
        #expect(monitor.isOnLocalNetwork)
    }
}

// MARK: - TestDelegate

/// Records `localNetworkMonitor(didChangeIsOnLocalNetwork:)` callbacks
/// so tests can assert call shape and ordering.
@MainActor
private final class TestDelegate: LocalNetworkMonitorDelegate {
    var receivedValues: [Bool] = []

    func localNetworkMonitor(didChangeIsOnLocalNetwork isOnLocalNetwork: Bool) {
        receivedValues.append(isOnLocalNetwork)
    }
}
