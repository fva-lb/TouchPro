//
//  TUCCursorUtilities.h
//  Touch Up Core
//
//  Created by Sebastian Hueber on 11.02.23.
//

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

@interface TUCCursorUtilities : NSObject

+ (instancetype)sharedInstance;


@property CGFloat doubleClickTolerance;

/// Enables/disables inertial scrolling after a finger lifts.
@property (nonatomic) BOOL momentumScrollEnabled;

/// Playback mode: finger scrolling posts each move at once, with no smoothing, and glides on after liftoff
/// at the finger's release speed, the way iOS does. Inertia still follows `momentumScrollEnabled`.
@property (nonatomic) BOOL directScrollEnabled;

/// With `directScrollEnabled`: sub-pixel scroll deltas and a fixed-step 120 Hz inertia on its own queue,
/// instead of whole-pixel deltas with a carried remainder and an inertia timer on the main run loop.
@property (nonatomic) BOOL smoothDirectScrollEnabled;

/// Posts mouse and scroll events straight to the app under the finger (the pointer doesn't move) whenever the
/// touched window is an ordinary one; menus, the Dock, the menu bar and other system windows use the pointer.
@property (nonatomic) BOOL directDeliveryEnabled;

/// YES: drags in Chromium/Electron apps (text selection by hold-and-drag) go through the pointer. NO: everything goes direct.
@property (nonatomic) BOOL chromiumDragsUsePointer;

/// The pointer follows the finger while it scrolls (direct touch off), so it must stay visible.
@property (nonatomic) BOOL pointerFollowsScroll;

/// Opens Apps (Launchpad on older macOS).
- (void)showApps;
/// Presses Escape if Apps (Launchpad) is the frontmost app, to close it. Returns whether it was open.
- (BOOL)closeAppsIfShown;

/// With the pointer following the finger: hide it while the finger scrolls something (not over the desktop).
@property (nonatomic) BOOL hidesPointerWhenFollowScrolling;

/// When touches had to move the real pointer, put it back where it was once the touch is over.
@property (nonatomic) BOOL restoresPointerAfterTouch;
/// The settings above, plus the apps that always need them (QuickTime Player).
@property (nonatomic, readonly) BOOL directDeliveryActive;
@property (nonatomic, readonly) BOOL restoresPointerActive;

/// Set while this app believes Mission Control is open; direct delivery then leaves everything to the pointer.
@property (nonatomic) BOOL missionControlMayBeOpen;

/// The touch that is down started on window chrome (title bar, toolbar, window edge): the window server has
/// to see its press to move or resize the window, so direct delivery is skipped for it.
@property (nonatomic) BOOL directDeliveryBypass;

/// Where the next direct scroll lands (global display coordinates, the finger's starting point).
@property (nonatomic) CGPoint scrollLocation;

/// How quickly inertia slows down, in the old per-60Hz-frame terms (0.85-0.99). The default 0.92 gives
/// Android's scroll friction; higher values mean less friction and a longer glide.
@property (nonatomic) CGFloat momentumDecelerationPerFrame;

/// Scales how far and how long inertia glides (1.0 = Android). Inertia always starts at the release velocity.
@property (nonatomic) CGFloat momentumVelocityMultiplier;

/// Points per millimetre on the touchscreen, so inertia covers the same physical distance on any display.
@property (nonatomic) CGFloat momentumPointsPerMM;

/// Minimum finger velocity (px/s) needed to start inertial scrolling on liftoff.
@property (nonatomic) CGFloat momentumStartThreshold;

/// Hides the pointer while a finger scrolls, since scrolling leaves it where it was.
@property (nonatomic) BOOL hidesCursorWhileScrolling;

/// Keeps the pointer hidden at all times (independent of scrolling), for setups where it is never needed.
@property (nonatomic) BOOL hidesCursorAlways;

/// Where the touchscreen is (global coordinates, top-left origin). With `hidesCursorAlways` on, the pointer is hidden
/// only while it is on that display; on any other display it shows as usual. Without a frame it is hidden everywhere.
@property (nonatomic, copy, nullable) CGRect (^touchscreenFrameProvider)(void);

- (CGPoint)currentCursorLocation;

- (void)moveCursorTo:(CGPoint)aLocation;
/// Puts the pointer at `aLocation` before a system gesture (switching spaces, Mission Control, Apps), which
/// acts on the display under the pointer. It goes back afterwards when "return pointer" is on.
- (void)movePointerForSystemGestureTo:(CGPoint)aLocation;
/// Moves the pointer without ending a scroll or its inertia, e.g. to where a scrolling finger lifted.
- (void)movePointerKeepingScrollTo:(CGPoint)aLocation;

- (void)performClickAt:(CGPoint)aLocation;

/// Moves the pointer by `delta` like a mouse does: a real pointer move, with the movement carried in the event so
/// Mission Control and other hover-driven UI see a mouse that moved. It stays where it is put (nothing brings it back).
- (void)movePointerByDelta:(CGPoint)delta;

/// For the next `seconds`, mouse events carry no held modifier keys (the remote click keys must not turn a click into another one).
- (void)ignoreHeldModifiersForClicksFor:(NSTimeInterval)seconds;

/// Whether the frontmost app is a Chromium browser and the point is on a YouTube video (not its controls).
/// `frame` receives the video's frame, so callers can tell its left half from its right half.
- (BOOL)isYouTubeVideoAtLocation:(CGPoint)aLocation frame:(CGRect *)frame;
/// Skips 10 seconds forward or back in the YouTube video (the "l" and "j" keys). NO, and nothing is sent, when
/// a text field has the keyboard focus, where the keys would be typed.
- (BOOL)seekYouTubeVideoForward:(BOOL)forward;
/// Turns full screen on or off in the YouTube video (the "f" key). NO, and nothing is sent, as for seeking.
- (BOOL)toggleYouTubeFullscreen;

typedef NS_ENUM(NSInteger, TUCQuickTimeRegion) {
    TUCQuickTimeRegionNone,     // not QuickTime Player, or its title bar, tabs and other chrome
    TUCQuickTimeRegionVideo,    // the video
    TUCQuickTimeRegionControls, // the block of playback controls over the video
};

/// Where the point is in the frontmost QuickTime Player window.
- (TUCQuickTimeRegion)quickTimeRegionAtLocation:(CGPoint)aLocation;
/// Starts or pauses QuickTime Player (the space bar).
- (void)toggleQuickTimePlayback;
/// Puts the pointer (hidden, and back where it was after `seconds`) at `aLocation` and moves it there, so an app
/// that shows its controls while the pointer moves over it, like QuickTime, shows them.
- (void)hoverPointerAt:(CGPoint)aLocation forSeconds:(CFTimeInterval)seconds;

- (void)performSecondaryClickAt:(CGPoint)aLocation;

- (void)dragCursorTo:(CGPoint)aLocation phase:(NSTouchPhase)phase;
- (void)stopDraggingCursor;

- (void)scroll:(CGPoint)translation phase:(NSTouchPhase)phase;
/// Ends an ongoing scroll gesture without inertia, e.g. when the touch turns into another gesture.
- (void)endScrollGesture;
@property (readonly) BOOL isMomentumScrolling;
/// Current inertia speed in points per second, 0 when inertia isn't running.
@property (readonly) CGFloat momentumScrollSpeed;

/// How far a pinch zooms: the finger-distance ratio is raised to this power (1 = exactly with the fingers).
@property (nonatomic) CGFloat pinchZoomExponent;

/// Pinching: the distance between the two fingers (points) and the point between them. The zoom follows
/// the ratio of distances, smoothed and posted once per display frame.
- (void)updatePinchSpan:(CGFloat)span center:(CGPoint)center;
- (void)stopMagnifying;

- (void)beginHoldingShortcutSpec:(NSString *)shortcutSpec;
- (void)endHeldShortcut;
- (void)performShortcutChordSpec:(NSString *)shortcutSpec;
- (void)performKeyCode:(CGKeyCode)keyCode modifierFlags:(CGEventFlags)flags;
- (void)performShortcutSequenceSpec:(NSString *)shortcutSequenceSpec;
- (void)performMissionControl;

/// Moves to the space on the right (YES) or left (NO), like Control-Right or Control-Left Arrow.
- (void)switchSpaceToRight:(BOOL)toRight;

/// Whether spaces can follow the fingers like a trackpad swipe (needs private macOS functions).
@property (readonly) BOOL canSwipeSpacesContinuously;
/// A trackpad-like swipe between spaces: the spaces follow `progress` (1 = one whole space; positive
/// moves towards the space on the left, as fingers moving right do) and bounce back at the ends.
- (void)beginSpaceSwipe;
- (void)updateSpaceSwipeProgress:(CGFloat)progress;
/// Lets go: macOS finishes the switch, or springs back if `cancelled`. `velocity` (progress per
/// second) paces the animation.
- (void)endSpaceSwipeWithVelocity:(CGFloat)velocity cancelled:(BOOL)cancelled;


@end

NS_ASSUME_NONNULL_END
