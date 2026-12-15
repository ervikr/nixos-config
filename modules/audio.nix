{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    easyeffects
    rnnoise-plugin   # the noise-suppression effect EasyEffects loads
    qpwgraph         # optional: see the PipeWire graph
    android-mic      # Use your Android phone as a microphone for your PC
  ];
}
