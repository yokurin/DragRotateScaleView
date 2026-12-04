//
//  DragRotateScaleView.swift
//  DragRotateScaleView
//
//  Created by Tsubasa Hayashi on 2018/09/20.
//

import UIKit

public class DragRotateScaleView: UIView {

    public weak var delegate: DragRotateScaleViewDelegate?

    /// The cumulative rotation, in radians, applied by this view's rotation gesture
    /// and `rotated(by:)`. Assigning `transform` directly does not update this value.
    public private(set) var rotation: CGFloat = 0

    private var manipulationGestureRecognizers: [UIGestureRecognizer] = []

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupGesture()
    }

    public required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setupGesture()
    }

    override open func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        moveToFront()
    }

    private func setupGesture() {
        let panGestureRecognizer = UIPanGestureRecognizer(target: self, action: #selector(panGesture(_:)))
        let pinchGestureRecognizer = UIPinchGestureRecognizer(target: self, action: #selector(pinchGesture(_:)))
        let rotateGestureRecognizer = UIRotationGestureRecognizer(target: self, action: #selector(rotateGesture(_:)))
        let doubleTapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(doubleTapGesture(_:)))
        doubleTapGestureRecognizer.numberOfTapsRequired = 2
        let longPressGestureRecognizer = UILongPressGestureRecognizer(target: self, action: #selector(longPressGesture(_:)))

        manipulationGestureRecognizers = [panGestureRecognizer, pinchGestureRecognizer, rotateGestureRecognizer]
        for recognizer in manipulationGestureRecognizers {
            recognizer.delegate = self
        }

        addGestureRecognizer(panGestureRecognizer)
        addGestureRecognizer(pinchGestureRecognizer)
        addGestureRecognizer(rotateGestureRecognizer)
        addGestureRecognizer(doubleTapGestureRecognizer)
        addGestureRecognizer(longPressGestureRecognizer)
    }

    @objc
    func panGesture(_ sender: UIPanGestureRecognizer) {
        delegate?.willPanGesture(sender, view: self)
        let move = sender.translation(in: self)
        transform = transform.translatedBy(x: move.x, y: move.y)
        sender.setTranslation(CGPoint.zero, in: self)
        delegate?.didPanGesture(sender, view: self)
    }

    @objc
    func pinchGesture(_ sender: UIPinchGestureRecognizer) {
        delegate?.willPinchGesture(sender, view: self)
        transform = transform.scaledBy(x: sender.scale, y: sender.scale)
        delegate?.didPinchGesture(sender, view: self)
        sender.scale = 1
    }

    @objc
    func rotateGesture(_ sender: UIRotationGestureRecognizer) {
        delegate?.willRotateGesture(sender, view: self)
        rotation += sender.rotation
        transform = transform.rotated(by: sender.rotation)
        delegate?.didRotateGesture(sender, view: self)
        sender.rotation = 0
    }

    @objc
    func doubleTapGesture(_ sender: UITapGestureRecognizer) {
        delegate?.doubleTapGesture(sender, view: self)
    }

    @objc
    func longPressGesture(_ sender: UILongPressGestureRecognizer) {
        delegate?.longPressGesture(sender, view: self)
    }

    private func moveToFront() {
        superview?.bringSubviewToFront(self)
    }

    /// Adds a rotation in radians while preserving the current scale and translation.
    public func rotated(by radians: CGFloat) {
        transform = transform.rotated(by: radians)
        rotation += radians
    }
}

extension DragRotateScaleView: UIGestureRecognizerDelegate {
    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                                  shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        // Only combine this view's built-in manipulation gestures. Do not opt
        // custom gestures, taps, long presses, or a parent scroll view into this policy.
        return manipulationGestureRecognizers.contains { $0 === gestureRecognizer }
            && manipulationGestureRecognizers.contains { $0 === otherGestureRecognizer }
    }
}
