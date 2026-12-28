# Changelog

## [Unreleased]

### Added
- Wired `hltensor/gpu_prefill` (`GpuPrefill`, chunk=64) onto the open `GpuGraph` path in `src/hlinfer.hln` with zero duplicate VRAM uploads and clean fallback to existing `gpu_state`/CPU paths.
- Added runtime LoRA adapter loading and merging (`--lora`, `--model-name`, `merge_lora_into_linear`, `apply_lora_to_model`) and opt-in edit verification nudge (`--verify-edits`) in `src/hlinfer.hln` and `src/agent.hln`.
- Added 6-language workspace tooling (`src/tools_lang.hln`: `project_detect`, `file_outline`, `build_and_test`, `extract_diagnostics` for H, HV, V, C, C++, Rust, and Go), edit snapshot/revert history (`EditSnapshot`, `revert_last_edit` in `src/tools.hln`), diagnostic-preserving message compaction (`compact_agent_messages` in `src/agent.hln`), and unit tests in `tests/agent_6lang_test.hln`.
- Added interactive model selector for `hlinfer chat` (and TTY `hlinfer agent` / `hlinfer serve` when called without a model), defaulting `--device` to `auto` so Vulkan GPU is used automatically when available, labeling complete cached models `[ready]` and interrupted downloads `[resume]`, and showing the real model name and active device in the chat banner.
- Added Vulkan GPU upload support for native `q4_k_rep` and `q8_k_rep` weights (`upload_linear_to_gpu`, `try_attach_gpu`) so `--device gpu` runs directly on the default `.hlmap` cache without falling back to `q4_0`.
- Added short coding alias `coder` (`Qwen/Qwen2.5-Coder-7B-Instruct`) and updated CLI usage output to show `--device cpu|gpu|auto` on `serve`/`agent` and a quick-start coding command.
- Optional HV ("H Vigil") Dual-Plane sandbox mode (`--sandbox hv`) for `hlinfer agent` and `hlinfer serve` (`src/hv_sandbox.hln`, `src/tools.hln`, `src/agent.hln`, `src/server.hln`, `src/hlinfer.hln`): pure-H `HVHM` pipe-IPC host client (zero `hv_os.o` link dependency, spawned before inference threads), workspace-scoped `agent_guard.hlv` compiled via `hvc build --attest` routing `read_file`/`write_file`/`edit_file` through `with_intent(mode: EffectMode.staged)` + `RESOLVE_BENEATH` + `HlinferAgentWarden` (`entropy_spike -> Action.revoke`, `ipc_burst`, `intent_violation`), zero-capability `server_guard.hlv` screening POST HTTP request bodies, and live E2E kernel-sandbox tests in `tests/hv_sandbox_test.hln`.
- Wired `nemotron_h` into `hlinfer serve` (OpenAI/Codex HTTP/SSE API) and `hlinfer agent` (interactive and one-shot workspace coding agent) via `NemotronSession`, `nemotron_generate_stream_ex` (exact strict-prefix Mamba-2/KV state reuse with clean reset on divergence), and `make_nemotron_gen_backend` in `src/hlinfer.hln`, with regression tests in `tests/preflight_test.hln`.

## 0.2.0

### Added
- Pre-pull `config.json` safety and compatibility preflight (`preflight_config_json`, safetensors-only shard validation, and multimodal vision-only shard skipping in `filter_index_shards_for_arch`) in `src/hlinfer.hln`, live Hugging Face Hub listing (`hlinfer list --remote [query]` and `hlinfer search [query]`), expanded curated alias catalog (including `muse-glimmer:30b`, `nemotron-cascade:30b`, `qwen2.5:{7b,14b,32b}`, `qwen2.5-coder:32b`, `deepseek-r1:32b`), `HLMAP002` cache support for Muse-Glimmer text-only inference (`use_embed_norm`, `rmsnorm_unit_offset`, `use_weightless_qk_norm`, sliding-window RoPE + global NoPE, gated attention, and logit softcapping), `nemotron_h` CLI routing (`chat` and `run`), and tests in `tests/preflight_test.hln`.
- KV-cache prefix reuse (`common_prefix_len`, `rewind_session_for_prefix`, `generate_stream_ex`) across consecutive turns and API requests, reporting `cached_tokens` vs newly prefilled tokens with bit-identical output to a full prefill.
- Streaming stop-sequence filtering (`StopFilter`), `<think>...</think>` reasoning extraction (`split_think_tags`, `ThinkStreamParser`), Hermes/Qwen `<tool_call>` parsing and multi-turn chat template formatting (`src/chat_template.hln`), and `config.json` `rope_scaling` support for extended context windows.
- OpenAI and Codex CLI compatible HTTP/1.1 API server (`hlinfer serve`, `src/server.hln`) implementing `GET /health`, `GET /v1/models`, `POST /v1/chat/completions` (JSON + SSE + `tool_calls` + `reasoning_content` + usage), and `POST /v1/responses` (JSON + SSE + `function_call` + `function_call_output`), with optional bearer auth (`--api-key`) and CORS headers.
- Built-in local coding agent (`hlinfer agent`, `src/agent.hln`, `src/tools.hln`) supporting interactive and one-shot modes, workspace-confined tools (`read_file`, `write_file`, `edit_file` with diff previews, `list_dir`, `find_files`, `grep_search`, `run_command`), approval policies (`ask`, `auto`, `read-only`), `AGENTS.md` context injection, and `/compact` / `/approval` slash commands.
- Expanded built-in coding model aliases (`qwen2.5-coder:7b`, `qwen2.5-coder:14b`, `qwen3:8b`, `qwen3:14b`, `qwen3:32b`, `deepseek-r1:7b`, `deepseek-r1:14b`) and optional Vulkan compute selection (`--device cpu|gpu|auto` via `hltensor/gpu` for `f32`, `q8_0`, and `q4_0` weights with CPU fallback).
- Regression tests in `tests/hlinfer_test.hln`, `tests/chat_tools_test.hln`, and `tests/server_agent_test.hln` covering KV-cache prefix reuse parity, RoPE scaling, stop sequences, tool-call parsing, workspace path confinement, live loopback HTTP/SSE endpoints, and end-to-end agent tool loops.

### Changed
- Updated `hltensor` dependency pin in `h.toml` and `h.lock` to `hlangdev/hllibs` `v0.5.0`.
- Changed project license from MIT to BSD-3-Clause ([LICENSE](LICENSE)).
- Updated repository and dependency URLs in `h.toml`, `h.lock`, `CONTRIBUTING.md`, and `scripts/install.sh` from `buntatoes` to `hlangdev` (`fb05553`).

### Removed
- Removed `CLA.md` and `.github/PULL_REQUEST_TEMPLATE.md` (`795387d`).

## 0.1.0

### Added
- Standalone single-file H implementation (`src/hlinfer.hln`) usable both as an importable library (`import "hlinfer"`) and a native LLVM `-O3` CLI/TUI binary, pinned to `hltensor@v0.2.0` (`buntatoes/hllibs`).
- HTTPS streaming Hugging Face Hub puller (`pull_model` / `stream_download_file`): resolves built-in shorthand aliases (`qwen3:*`, `qwen2.5-coder:*`, `smollm2:*`, `llama3.2:*`) or arbitrary `owner/repo` specs, downloads `config.json`, `tokenizer.json`, optional `model.safetensors.index.json`, and shards atomically via `.part` files with progress reporting, HTTP 301-308 redirect following, cross-host `Authorization` stripping for `HF_TOKEN`, and `HF_ENDPOINT`/`HLINFER_HOME` overrides.
- Zero-copy read-only `mmap` cache (`save_hlmap` / `open_hlmap` `HLMAP001`): writes quantized weights, optional QKV biases, and optional `q_norm`/`k_norm` vectors aligned to 64 bytes and maps them directly on subsequent runs, falling back cleanly on corrupt or stale cache files.
- `@[nogc]` single-thread forward path (`forward_token_nogc` with lexical `with_arena` scratch allocation) and multi-threaded `QuantPool` decode path (`advance_token`), sharing `apply_attn_post` across Qwen3 `q_norm`/`k_norm`, GQA, split-half NeoX and standard RoPE, optional QKV bias, and SwiGLU blocks.
- Interactive ANSI streaming terminal chat UI (`/reset`, `/think`, `/quit`), CLI subcommands (`chat`, `run`, `pull`, `list`, `aliases`, `rm`, `bench`, `--version`, `--help`), `Makefile`, `scripts/install.sh`, `man/man1/hlinfer.1`, and `tests/hlinfer_test.hln`.
