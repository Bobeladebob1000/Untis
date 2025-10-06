export interface RotaryEvent {
  value: number;
  // Fügen Sie hier optional weitere Eigenschaften wie rotationDirection hinzu
}

export declare function onRotaryInput(fn: (event: RotaryEvent) => boolean): void;
