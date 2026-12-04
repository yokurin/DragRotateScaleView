import UIKit
import XCTest
@testable import DragRotateScaleView

final class DragRotateScaleViewTests: XCTestCase {
    func testBuiltInManipulationGesturesRecognizeTogether() throws {
        let view = DragRotateScaleView(frame: .zero)
        let pan = try XCTUnwrap(view.gestureRecognizers?.first { $0 is UIPanGestureRecognizer })
        let pinch = try XCTUnwrap(view.gestureRecognizers?.first { $0 is UIPinchGestureRecognizer })
        let rotation = try XCTUnwrap(view.gestureRecognizers?.first { $0 is UIRotationGestureRecognizer })

        for recognizer in [pan, pinch, rotation] {
            XCTAssertTrue(recognizer.delegate === view)
            for other in [pan, pinch, rotation] where other !== recognizer {
                XCTAssertEqual(
                    recognizer.delegate?.gestureRecognizer?(recognizer, shouldRecognizeSimultaneouslyWith: other),
                    true
                )
            }
        }
    }

    func testSimultaneousRecognitionDoesNotIncludeOtherGestures() throws {
        let view = DragRotateScaleView(frame: .zero)
        let pan = try XCTUnwrap(view.gestureRecognizers?.first { $0 is UIPanGestureRecognizer })
        let tap = try XCTUnwrap(view.gestureRecognizers?.first { $0 is UITapGestureRecognizer })
        let longPress = try XCTUnwrap(view.gestureRecognizers?.first { $0 is UILongPressGestureRecognizer })
        let customPinch = UIPinchGestureRecognizer()
        view.addGestureRecognizer(customPinch)
        let scrollView = UIScrollView()
        scrollView.addSubview(view)

        for other in [tap, longPress, customPinch, scrollView.panGestureRecognizer] {
            XCTAssertFalse(view.gestureRecognizer(pan, shouldRecognizeSimultaneouslyWith: other))
            XCTAssertFalse(view.gestureRecognizer(other, shouldRecognizeSimultaneouslyWith: pan))
        }
    }

    func testPanUsesTheSameScreenDistanceAfterScalingAndRotation() {
        let container = UIView(frame: CGRect(x: 0, y: 0, width: 400, height: 400))
        let view = DragRotateScaleView(frame: CGRect(x: 100, y: 100, width: 100, height: 100))
        container.addSubview(view)
        view.transform = CGAffineTransform(rotationAngle: .pi / 3).scaledBy(x: 2, y: 2)
        let before = view.transform
        // UIKit ignores synthetic translation on an idle recognizer without real
        // touches. Supply the input delta through an override while retaining
        // UIKit's view-coordinate conversion and the production pan handler.
        let pan = TranslationPanGestureRecognizer()
        pan.referenceView = container
        view.addGestureRecognizer(pan)
        pan.setTranslation(CGPoint(x: 30, y: -20), in: container)
        XCTAssertEqual(pan.translation(in: container), CGPoint(x: 30, y: -20))

        view.panGesture(pan)

        assertTransform(
            view.transform,
            equals: CGAffineTransform(a: before.a, b: before.b, c: before.c, d: before.d, tx: 30, ty: -20)
        )
        XCTAssertEqual(pan.translation(in: container).x, 0, accuracy: 0.0001)
        XCTAssertEqual(pan.translation(in: container).y, 0, accuracy: 0.0001)
    }

    func testPinchIsIncrementalAndPreservesTranslation() {
        let view = DragRotateScaleView(frame: .zero)
        view.transform = CGAffineTransform(translationX: 30, y: -20)
        let pinch = UIPinchGestureRecognizer()
        pinch.scale = 2

        view.pinchGesture(pinch)
        XCTAssertEqual(pinch.scale, 1)
        pinch.scale = 1.5
        view.pinchGesture(pinch)

        assertTransform(view.transform, equals: CGAffineTransform(a: 3, b: 0, c: 0, d: 3, tx: 30, ty: -20))
        XCTAssertEqual(pinch.scale, 1)
    }

    func testGestureAndProgrammaticRotationAccumulateInRadians() {
        let view = DragRotateScaleView(frame: .zero)
        view.transform = CGAffineTransform(translationX: 30, y: -20).scaledBy(x: 2, y: 2)
        let before = view.transform
        view.rotated(by: .pi / 4)
        let gesture = UIRotationGestureRecognizer()
        gesture.rotation = .pi / 4

        view.rotateGesture(gesture)

        XCTAssertEqual(view.rotation, .pi / 2, accuracy: 0.0001)
        XCTAssertEqual(gesture.rotation, 0)
        assertTransform(view.transform, equals: before.rotated(by: .pi / 2))
    }

    func testPinchDelegateObservesTransformBeforeAndAfterUpdate() {
        let view = DragRotateScaleView(frame: .zero)
        let delegate = RecordingDelegate()
        view.delegate = delegate
        let pinch = UIPinchGestureRecognizer()
        pinch.scale = 2

        view.pinchGesture(pinch)

        XCTAssertEqual(delegate.events, ["willPinch", "didPinch"])
        XCTAssertEqual(delegate.observedScales, [1, 2])
        // Preserve the existing contract: didPinch sees the input delta before it resets.
        XCTAssertEqual(delegate.observedGestureScales, [2, 2])
        XCTAssertEqual(pinch.scale, 1)
    }

    func testViewDoesNotRetainItsDelegate() {
        let view = DragRotateScaleView(frame: .zero)
        var delegate: RecordingDelegate? = RecordingDelegate()
        weak var weakDelegate = delegate
        view.delegate = delegate

        delegate = nil

        XCTAssertNil(weakDelegate)
        XCTAssertNil(view.delegate)
    }

    private func assertTransform(_ actual: CGAffineTransform,
                                 equals expected: CGAffineTransform,
                                 file: StaticString = #file,
                                 line: UInt = #line) {
        XCTAssertEqual(actual.a, expected.a, accuracy: 0.0001, file: file, line: line)
        XCTAssertEqual(actual.b, expected.b, accuracy: 0.0001, file: file, line: line)
        XCTAssertEqual(actual.c, expected.c, accuracy: 0.0001, file: file, line: line)
        XCTAssertEqual(actual.d, expected.d, accuracy: 0.0001, file: file, line: line)
        XCTAssertEqual(actual.tx, expected.tx, accuracy: 0.0001, file: file, line: line)
        XCTAssertEqual(actual.ty, expected.ty, accuracy: 0.0001, file: file, line: line)
    }
}

private final class TranslationPanGestureRecognizer: UIPanGestureRecognizer {
    weak var referenceView: UIView?
    private var referenceTranslation = CGPoint.zero

    override func translation(in view: UIView?) -> CGPoint {
        guard let referenceView = referenceView else { return .zero }
        let origin = referenceView.convert(CGPoint.zero, to: view)
        let translated = referenceView.convert(referenceTranslation, to: view)
        return CGPoint(x: translated.x - origin.x, y: translated.y - origin.y)
    }

    override func setTranslation(_ translation: CGPoint, in view: UIView?) {
        guard let referenceView = referenceView else { return }
        let origin = referenceView.convert(CGPoint.zero, from: view)
        let translated = referenceView.convert(translation, from: view)
        referenceTranslation = CGPoint(x: translated.x - origin.x, y: translated.y - origin.y)
    }
}

private final class RecordingDelegate: DragRotateScaleViewDelegate {
    var events: [String] = []
    var observedScales: [CGFloat] = []
    var observedGestureScales: [CGFloat] = []

    func willPinchGesture(_ sender: UIPinchGestureRecognizer, view: DragRotateScaleView) {
        events.append("willPinch")
        observedScales.append(view.transform.a)
        observedGestureScales.append(sender.scale)
    }

    func didPinchGesture(_ sender: UIPinchGestureRecognizer, view: DragRotateScaleView) {
        events.append("didPinch")
        observedScales.append(view.transform.a)
        observedGestureScales.append(sender.scale)
    }
}
