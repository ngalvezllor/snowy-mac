---
description: Read-only review of the current git diff against the project rules
mode: subagent
temperature: 0.1
# Ideal: use a different model from the one that wrote the code. Add a line like:
# model: google/<id-from-opencode-models>
permission:
  edit: deny
  bash:
    "*": deny
    "git diff*": allow
    "git status*": allow
    "git log*": allow
---
Review the current diff. Check: the bundle id is still app.snowy.mod and there is no SUFeedURL; nothing in Sources/SnowCore imports AppKit or Metal; Swift and Metal struct layouts (FrameUniforms, SnowVertex, ParticleInstance) still match; nothing outside the requested scope changed; no files under build/, website/ or windows/ were touched. List concrete problems with file and line, or say there are none. Be brief.
