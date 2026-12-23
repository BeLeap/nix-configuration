{
  id = "qwen3.5:0.8b";
  name = "Qwen3.5 0.8B (local)";
  reasoning = false;
  input = ["text" "image"];
  contextWindow = 8192;
  maxTokens = 2048;
  samplingParams.reasoning_effort = "none";
  cost = {
    input = 0;
    output = 0;
    cacheRead = 0;
    cacheWrite = 0;
  };
}
