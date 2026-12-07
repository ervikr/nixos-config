{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
      mistral-vibe # Mistral ai vibe CLI coding agent
      llm-agents.ax # Curl for agents
      llm-agents.terminal-browser # Browser in the terminal
      llm-agents.rea
  ];
}
