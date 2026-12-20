# Changelog

## [Unreleased]

### Changed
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
