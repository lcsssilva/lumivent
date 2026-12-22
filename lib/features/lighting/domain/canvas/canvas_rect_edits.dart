import 'dart:math' as math;

import 'canvas_rect.dart';
import 'led_layout.dart';

/// Smallest size a resize leaves a device, in canvas units.
const _minWidth = 10.0, _minHeight = 6.0;

/// New size after a resize. [room] is the space left to the canvas edge; when
/// it is below [min] the result is [room] (never throws).
double resizeExtent(double size, double delta, double min, double room) =>
    (size + delta).clamp(math.min(min, room), room).toDouble();

/// The user's edits of a device placement, shared by the mouse and the
/// keyboard: both keep the device inside the canvas.
extension CanvasRectEdits on CanvasRect {
  CanvasRect movedBy(double dx, double dy) => CanvasRect(
    (x + dx).clamp(0.0, canvasWidth - w),
    (y + dy).clamp(0.0, canvasHeight - h),
    w,
    h,
  );

  /// Grows or shrinks from the bottom-right corner; the top-left one stays.
  CanvasRect resizedBy(double dw, double dh) => CanvasRect(
    x,
    y,
    resizeExtent(w, dw, _minWidth, canvasWidth - x),
    resizeExtent(h, dh, _minHeight, canvasHeight - y),
  );
}
