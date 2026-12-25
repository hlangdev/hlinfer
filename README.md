# hlinfer

[![License: BSD-3-Clause](https://img.shields.io/badge/License-BSD_3--Clause-green.svg)](LICENSE)

Standalone local LLM runner, OpenAI/Codex API server, and local coding agent written in **H**, built on [`hltensor`](https://github.com/hlangdev/hllibs/tree/main/hltensor).

`hlinfer` downloads `.safetensors` models from Hugging Face, runs pre-pull compatibility checks, quantizes weights (`Q4_K`, `Q8_K`, `Q4_0`, `Q8_0`, or `FP32`) into a memory-mapped cache, and runs inference on CPU or Vulkan GPU (`--device auto|gpu|cpu`, default `auto`) without Python, PyTorch, CUDA, or C++.

> [!WARNING]
> Targets Linux `x86_64` only. Built and tested on Linux `x86_64`; behavior on other hardware or operating systems is untested.

> [!NOTE]
> AI was used throughout development of this project.

## Installation

Requires the [H toolchain](https://github.com/hlangdev/h-lang) (`hlc` and `hlpkg`).

### Install Script

```sh
curl -fsSL https://raw.githubusercontent.com/hlangdev/hlinfer/main/scripts/install.sh | sh
```

Set `PREFIX=/usr/local` to install into a custom prefix.

### `hlpkg`

```sh
hlpkg install hlangdev/hlinfer --name hlinfer
```

### Build from Source

```sh
git clone https://github.com/hlangdev/hlinfer.git
cd hlinfer
make build
make test
make install
```

`make install` installs the binary to `~/.local/bin/hlinfer` and the manual page to `~/.local/share/man/man1/hlinfer.1` (`man 1 hlinfer`).

### Use as an H Library

Add `hlinfer` to `h.toml`:

```toml
[dependencies]
hlinfer = { github = "hlangdev/hlinfer" }
```

Import it in H:

```hln
import "hlinfer" as infer
```

## Quick Start

Pick a model interactively (or pass a built-in alias, a local checkpoint directory, or any Hugging Face `owner/repo`):

```sh
hlinfer chat
hlinfer qwen3:1.7b
```

Run a single prompt:

```sh
hlinfer run qwen2.5-coder:1.5b "Write a binary search in C" --quant q4 -n 256
```

Adjust sampling, select CPU or Vulkan GPU execution, disable Qwen3 thinking output, or run against a local checkpoint directory:

```sh
hlinfer chat ./my-model --device auto --no-think --temp 0.2 --ctx 4096
```

Start the OpenAI and Codex CLI compatible HTTP/1.1 API server (`GET /health`, `GET /v1/models`, `POST /v1/chat/completions`, `POST /v1/responses` with SSE streaming, tool calls, and optional bearer auth):

```sh
hlinfer serve coder --host 127.0.0.1 --port 8080 --api-key "$API_KEY"
```

Start the built-in local coding agent (workspace-confined file, search, and command tools with `ask`, `auto`, or `read-only` approval policies and `AGENTS.md` context loading), or enable optional [HV ("H Vigil")](https://github.com/hlangdev/hv-lang) dual-plane sandboxing with `--sandbox hv`:

```sh
hlinfer agent coder --cwd . --approval ask
hlinfer agent coder "Add unit tests for parser.hln" --sandbox hv
hlinfer serve coder --sandbox hv
```

Browse Hugging Face models live, manage cached models, and run the built-in GQA microbenchmark:

```sh
hlinfer search qwen2.5-coder
hlinfer list --remote
hlinfer pull smollm2:360m
hlinfer list
hlinfer aliases
hlinfer rm smollm2:360m
hlinfer bench -T 8
```

For private or gated Hugging Face repositories, set `HF_TOKEN` in the environment (authorization headers are stripped on cross-host CDN redirects). Set `HLINFER_HOME` to change the cache directory from `~/.cache/hlinfer`.

## Architecture

- **Modular H implementation (`src/`):** CLI and runtime (`hlinfer.hln`), chat templates and tool-call parsing (`chat_template.hln`), HTTP/SSE server (`server.hln`), local coding agent and workspace tools (`agent.hln`, `tools.hln`), and optional HV dual-plane sandbox bridge (`hv_sandbox.hln`).
- **Arena-backed decode & KV prefix reuse:** Single-threaded decode (`-T 1`) runs inside `@[nogc]` code using lexically scoped `with_arena` scratch buffers; consecutive chat turns and API requests reuse matching KV-cache and Mamba-2 prefixes.
- **Memory-mapped cache & preflight:** Pulls check `config.json` compatibility before fetching `.safetensors` shards (skipping unused vision-only shards on multimodal checkpoints). First load quantizes BF16/FP16 weights into a 64-byte-aligned `model.<quant>.hlmap` file mapped read-only via `mmap`.
- **Supported model families:** LLaMA, Qwen2.5, Qwen3 (including per-head `q_norm` and `k_norm`), SmolLM2, Muse-Glimmer (text-only), and Nemotron-H hybrid (Mamba-2 + MoE + GQA) via `hltensor`.
- **CPU and Vulkan GPU execution:** Runs SIMD-accelerated CPU kernels (`Q4_K`, `Q8_K`, `Q4_0`, `Q8_0`, `FP32`) and optional Vulkan compute offload via `hltensor/gpu` (including native `q4_k_rep` and `q8_k_rep` weights, selected automatically with `--device auto` and falling back to CPU when unavailable).
- **Optional HV sandbox (`--sandbox hv`):** When `hvc` is installed, `agent` and `serve` can route workspace file operations and HTTP POST screening through compiled `.hlv` Broker/Target guard binaries over pipe IPC.

## Documentation and Contributing

- **[CHANGELOG.md](CHANGELOG.md) and [GitHub Releases](https://github.com/hlangdev/hlinfer/releases):** Release history.
- **[man/man1/hlinfer.1](man/man1/hlinfer.1):** Command-line reference.
- **[CONTRIBUTING.md](CONTRIBUTING.md):** Build, test, and pull request guidelines.

## License

BSD 3-Clause License (`Copyright (c) 2026 buntatoes`). See [LICENSE](LICENSE).
