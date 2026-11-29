---
name: bonzai-setup
description: Set up Bonzai for this project. Use right after Bonzai is installed, or when the person asks to set up or connect Bonzai.
---

Set up Bonzai for this project. Call get_setup_status and follow next.say. After each step, call it again with wait_seconds 40: it answers as soon as the person finishes, so never loop on it. Go on until next.step is null. Read this project's dependencies, config, env var names and deploy files to propose tools. Never read or send env values. Pass repository from this project's git remote.
