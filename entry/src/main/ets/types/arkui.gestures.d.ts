export enum SwipeDirection { Horizontal, Vertical }
export enum GestureMode { Parallel }
export class SwipeGesture {
  constructor(opts: { direction: SwipeDirection; distance: number });
  onAction(fn: (event?: GestureEvent) => void): SwipeGesture;
}
export class GestureEvent {
  offsetX: number;
  offsetY: number;
}
export class GestureGroup {
  constructor(mode: GestureMode, ...gestures: any[]);
}