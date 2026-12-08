//
//  TUCTouchInputManager.h
//  Touch Up Core
//
//  Created by Sebastian Hueber on 03.02.23.
//

#import <AppKit/AppKit.h>
#import "TUCTouchInputManager-C.h"
#import "TUCTouchDelegate.h"
#import "TUCTouch.h"

NS_ASSUME_NONNULL_BEGIN



@interface TUCTouchInputManager : NSObject

@property (weak, nonatomic) id<TUCTouchDelegate> delegate;

@property (strong, atomic) NSMutableSet<TUCTouch *> *touchSet;

/// Product name of the touchscreen being read, or nil when none is connected.
@property (nullable, readonly, copy) NSString *connectedTouchscreenName;

/// YES while the HID manager could not be opened, so touch data can't be read (often missing Input Monitoring).
@property (readonly) BOOL hidManagerOpenFailed;

/**
 Allows to deactiate that the framework processes touches to post them as mouse events.
 The default value is YES.
 */
@property BOOL postMouseEvents;


/**
 The maximal distance in mm that two taps may be apart from each other to count as double click
 */
@property CGFloat doubleClickTolerance;

/**
 How long the user has to hold before a drag gesture turns into holdAndDrag.
 */
@property NSTimeInterval holdDuration;

/**
 If a touch is no longer reported by the screen, wait for this number of incoming reports bevore deleting it from the touch set.
 */
@property NSInteger errorResistance;


/**
 If a touchscreen sometimes sends invalid touch data at location (0,0), activate this option to ignore them
 */
@property BOOL ignoreOriginTouches;

/**
 Enables/disables inertial scrolling after a finger lifts.
 Default value is YES.
 */
@property BOOL scrollInertiaEnabled;

/**
 Hides the pointer while scrolling. Default value is YES.
 */
@property (nonatomic) BOOL hidesCursorWhileScrolling;

/**
 Keeps the pointer hidden at all times. Default value is NO.
 */
@property (nonatomic) BOOL hidesCursorAlways;

/**
 Controls how quickly inertial scrolling slows down per 60Hz frame.
 Default matches the built-in tuning (0.95).
 */
@property CGFloat scrollInertiaDecelerationPerFrame;

/**
 Scales how far inertial scrolling glides after liftoff (1.0 = unchanged).
 */
@property CGFloat scrollInertiaVelocityMultiplier;

/**
 Controls how fast regular drag-to-scroll moves relative to finger travel.
 1.0 keeps the original speed.
 */
@property CGFloat scrollSpeedMultiplier;

/**
 How far a pinch zooms for the same finger spread: 1 zooms exactly with the fingers. Default 1.5.
 */
@property (nonatomic) CGFloat pinchZoomSpeed;

/**
 Enables/disables three-finger swipe recognition.
 Default value is YES.
 */
@property BOOL threeFingerSwipeEnabled;

/**
 Enables/disables switching spaces with a three-finger swipe left or right.
 Default value is YES.
 */
@property BOOL threeFingerSwipeSpacesEnabled;

/**
 Drags sliders, scroll bars, splitters and window title bars as soon as the finger moves, instead of
 scrolling unless the finger held still first. Uses Accessibility to see what is under the finger.
 Default value is YES.
 */
@property BOOL dragsControlsDirectly;

/**
 Helps with targets smaller than a fingertip: a finger near a divider, a window's edge or corner, or
 a window's close, minimize or zoom button gets it, the top of a window drags it in apps that don't
 report a title bar, and Mission Control's desktop close buttons are shown (by holding Option) while
 a finger is on the row of desktops.
 Default value is YES.
 */
@property BOOL assistsSmallTargets;

/**
 Nudges a tap toward the centre of any small, pressable element (an app's own small icon button, not
 just window chrome) the finger landed beside, using Accessibility to find it at that app's own
 position. Meant for touch targets a fingertip reliably misses, such as a tiny loop/repeat icon.
 Only takes effect while `assistsSmallTargets` is also YES. Default value is NO.
 */
@property BOOL smallButtonAssistEnabled;

/**
 A narrower, Playback-mode-specific sibling of `smallButtonAssistEnabled`: instead of reaching the
 same distance in every direction, a small button's clickable area is treated as double its own size,
 growing only downward and to the left of where it actually is. A finger that lands below or left of
 the button still clicks it; one above or to its right does not. Meant for a touch target that is
 both small and moving, such as a loop icon drifting along a scrolling waveform while a hand stays
 mostly on a keyboard, landing low and to the left of where the icon actually was by the time the
 finger touches down.
 Only takes effect while `assistsSmallTargets` is also YES. Default value is NO.
 */
@property BOOL directionalButtonAssistEnabled;

/**
 Playback-mode-specific: a finger that lands on a slider, scroll bar or splitter presses it at once,
 as if `holdDuration` were 0 for that touch only, so a fader grabs the moment it's touched and follows
 even a tiny or slow nudge. Touches anywhere else keep the normal hold timing (tap, drag-to-scroll,
 hold-and-drag). Only takes effect while `dragsControlsDirectly` is also YES. Default value is NO.
 */
@property BOOL pressesDraggableControlsImmediately;

/**
 A finger that lands on a slider (a fader, a volume or timeline knob) presses it at once, as if `holdDuration` were 0
 for that touch only; everything else keeps the normal hold timing. A narrower form of
 `pressesDraggableControlsImmediately` that needs no `dragsControlsDirectly`, no title-bar, edge or divider
 assists, and nothing but the slider role. Meant for Playback's faders. Default value is NO.
 */
@property BOOL slidersPressAtOnce;

/**
 Playback-mode-specific: one finger always presses the mouse button and drags (hold-and-drag) with no
 hold delay, and a lifted finger that never moved clicks. Two fingers moving together scroll, locked
 to the horizontal axis. A press off a slider waits a moment for a second finger and for the button
 searches, so it can still land on a small or directional button. Default value is NO.
 */
@property BOOL oneFingerAlwaysPresses;

/**
 Playback-mode-specific, an alternative to `oneFingerAlwaysPresses` (meant to be used instead of it): a
 finger that stays put and lifts is a tap (a click), a finger that travels more than 3 mm first scrolls
 the view sideways right away (direct, with inertia), and a finger that lands on a slider, scroll bar
 or splitter still presses it at once when `pressesDraggableControlsImmediately` is on. Holding still
 long enough still gives hold-and-drag. Default value is NO.
 */
@property BOOL oneFingerScrollsSideways;

/**
 Playback-mode-specific: the direct scroll posts sub-pixel deltas and runs its inertia in fixed 120 Hz steps
 on a private queue (modelled on TouchBridge's scroll), instead of the MacTouch-style engine. Default value is NO.
 */
@property (nonatomic) BOOL smoothDirectScroll;

/**
 The tap-and-scroll gesture style (see `oneFingerScrollsSideways`) in every app, not only Playback, with free
 scrolling in both directions: a still finger taps, one that travels 3 mm scrolls right away, and sliders,
 scroll bars and splitters still grab at once (needs `pressesDraggableControlsImmediately`). Default value is NO.
 */
@property (nonatomic) BOOL tapScrollStyleEverywhere;

/**
 Posts clicks, drags and scrolls straight to the app under the finger instead of moving the pointer there
 (like TouchBridge). Only used together with the tap-and-scroll style or Playback's gesture modes; touches on menus, the
 Dock, the menu bar and other system windows still go through the pointer. Default value is NO.
 */
@property (nonatomic) BOOL directDelivery;

/// With direct delivery off, the pointer travels with the finger while it scrolls. Default NO.
@property (nonatomic) BOOL pointerFollowsWhileScrolling;


/// With `pointerFollowsWhileScrolling`: hide the pointer while the finger scrolls something. Default YES.
@property (nonatomic) BOOL hidesPointerWhenFollowScrolling;

/**
 A single finger held still for one second opens the context menu (a secondary click), as a two-finger tap does,
 for places where two fingers are hard to land. Not on sliders, scroll bars or window chrome. Default value is NO.
 */
@property BOOL longHoldSecondaryClickEnabled;

/**
 Remote click: while the keys in `remoteClickModifierMask` (CGEventFlags: control, option, command, shift) are held,
 a single tap anywhere clicks where the pointer already is, so the pointer can be parked on something the finger can't
 reach (a growing Dock) and clicked from elsewhere. Other things the finger does while the keys are held are ignored.
 */
@property BOOL remoteClickEnabled;
@property NSUInteger remoteClickModifierMask;

/// A two-finger tap clicks where the pointer is (and two fingers held for a second right-click there). Default NO.
/// While this and `twoFingersMovePointer` are both off, no two-finger pointer logic runs, so two-finger scrolling is untouched.
@property BOOL twoFingerTapClicksAtPointer;

/// Moving two fingers together moves the pointer (relative, like a trackpad) instead of scrolling. Default NO.
@property BOOL twoFingersMovePointer;

/**
 Enables/disables four-finger swipe up recognition for the floating keyboard.
 Default value is YES.
 */
@property BOOL fourFingerSwipeUpKeyboardEnabled;

/**
 Shortcut chord held while a five-finger long press is active. Empty string disables the gesture.
 Example: "fn" or "cmd+shift".
 */
@property (copy) NSString *fiveFingerHoldShortcutSpec;

/// The five-finger hold shortcut and the four-finger left swipe sequence can each be switched off. Default YES.
@property BOOL fiveFingerHoldShortcutEnabled;
@property BOOL fourFingerSwipeLeftSequenceEnabled;

/**
 A five-finger hold shows or hides the pointer (once per hold) instead of pressing the shortcut chord.
 Default value is NO.
 */
@property BOOL fiveFingerHoldTogglesPointer;

/**
 Which hold shows and hides the pointer: 0 = none, 3 or 4 = that many fingers held still for a second,
 5 = five fingers held (the quick hold). Setting it also sets `fiveFingerHoldTogglesPointer`. Default 5.
 */
@property (nonatomic) NSInteger pointerToggleFingerCount;

/// Reverses the direction of the three-finger swipe left/right that moves between spaces.
@property BOOL threeFingerSwipeInverted;

/// Four fingers pinching together open Apps (Launchpad), and spreading apart close it, as on a Mac trackpad. Default YES.
@property BOOL fourFingerPinchShowsApps;

/**
 Shortcut sequence fired by a four-finger swipe left. Empty string disables the gesture.
 Example: "cmd+a, delete".
 */
@property (copy) NSString *fourFingerSwipeLeftSequenceSpec;

@property (readonly) NSInteger debugProcessFrameID;
@property (readonly) NSInteger debugActiveTouchCount;
@property (readonly) BOOL debugThreeFingerTracking;
@property (readonly) BOOL debugThreeFingerTriggered;
@property (readonly) NSInteger debugThreeFingerTouchCount;
@property (readonly) NSInteger debugThreeFingerUpwardTouchCount;
@property (readonly) CGFloat debugThreeFingerVerticalTravelMM;
@property (readonly) CGFloat debugThreeFingerHorizontalTravelMM;


- (void)start;

- (void)stop;



- (CGPoint)convertScreenPointRelativeToAbsolute:(CGPoint)relativePoint;


- (void)triggerSystemAccessibilityAccessAlert;

/**
 Presses and releases a single key, wrapped in key events for the modifiers in `flags`
 (control, option, shift, command).
 */
- (void)performKeyCode:(CGKeyCode)keyCode modifierFlags:(CGEventFlags)flags;

@end

NS_ASSUME_NONNULL_END
