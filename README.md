<p align="center">
  <img src="media/brand/banner.webp" alt="Apple.blood: an electrified blood drop with a blue Omega core. LLMs on Apple Silicon, compiled by Omega." width="100%">
</p>
<p align="center">
  <img src="media/brand/badge-license.png" alt="License: MIT" height="28">
  <a href="https://github.com/drakestapleton/omega-mv"><img src="media/brand/badge-compiler.png" alt="Compiler: Omega" height="28"></a>
  <a href="#what-it-runs"><img src="media/brand/badge-gpu.png" alt="Apple: M2 and Metal" height="28"></a>
  <a href="#the-scoreboard"><img src="media/brand/badge-api.png" alt="Binary: 330 KB" height="28"></a>
  <a href="#the-scoreboard"><img src="media/brand/badge-coldstart.png" alt="16 agents: 288 tok/s" height="28"></a>
  <a href="#the-scoreboard"><img src="media/brand/badge-decode.png" alt="Tokens: 1,024 of 1,024 match" height="28"></a>
</p>

# Apple.blood: LLMs on Apple Silicon, compiled by Omega

Omega compiles the `blood.cpp` LLM engine by Hemant Kumar, its 22 `.blood` files exactly as published, straight into one 330 KB program for Apple Silicon. It runs Llama 3.2 3B on the Metal GPU of an 8 GB MacBook Air, with 16 agents at once.

The GPU work runs on Omega's tuned versions of blood.cpp's Metal shaders, so the speed rows compare those with the originals.

<img src="media/brand/header-serve.png" alt="" width="100%">

## Run it

On an Apple Silicon Mac, with a Llama 3.2 3B Instruct Q4_0 `.gguf` file:

```sh
git clone https://github.com/drakestapleton/Apple.blood && cd Apple.blood
sh build.sh    # fetches the Omega compiler once, then builds out/apple-blood
sh check.sh    # opens the GPU and checks every Metal kernel
out/apple-blood generate /path/to/model.gguf --prompt "The capital of France is" -n 64 --temp 0
```

To repeat the speed comparison below, run `./repro.sh --bench --download-model` in [CUDA.blood](https://github.com/drakestapleton/CUDA.blood).

<img src="media/brand/header-scoreboard.png" alt="" width="100%">

## The scoreboard

<p align="center">
  <img src="media/brand/scoreboard.png" alt="M2 scoreboard, Omega against blood 0.0.22. 8 agents: 227.7 and 186.6 tokens a second. 16 agents: 288.0 and 235.5. Program size: 330 and 667 KB. Short-prompt first token: 479 and 381 ms." width="100%">
</p>

<details>
<summary>The numbers as a table</summary>

| MacBook Air M2, 8 GB | Omega | blood 0.0.22 |
|---|---:|---:|
| 8 agents, tokens a second | **227.7** | 186.6 |
| 16 agents, tokens a second | **288.0** | 235.5 |
| Shared-prefix attention, 8 agents | **4.79 ms** | 9.49 ms |
| Program size | **330 KB** | 667 KB |
| Cold compile of the 22 files | **68.1 ms** | 2,701.9 ms (156.0 ms warm) |
| Short-prompt first token, warm | 479.4 ms | 380.9 ms |

</details>

Measured 2026-12-27 with the Omega 2.1 build. Token for token, the output matched: 512 of 512 with 8 agents and 1,024 of 1,024 with 16. [Full study and receipts](https://github.com/drakestapleton/CUDA.blood/blob/main/docs/apple-silicon.md)

<img src="media/brand/header-models.png" alt="" width="100%">

## What it runs

| Model | Chip | Agents | Shared prompt |
|---|---|---:|---:|
| Llama 3.2 3B Instruct, Q4_0 | Apple M2, 10-core GPU | 8 and 16 | 3,072 tokens |

Checked 2026-12-31: Omega 2.1.7 compiles the same 22 files into a program of the same size, 330,432 bytes, and two builds are identical. That was built on Linux. Its first run on a Mac is up next.

<img src="media/brand/header-how.png" alt="" width="100%">

## How it works

```mermaid
flowchart LR
  B["22 .blood files<br/>as published"] --> O(["omc --mode blood<br/>Omega compiler"])
  O --> P["One 330 KB<br/>arm64 program"]
  P --> M["Metal GPU"]
```

<img src="media/brand/header-more.png" alt="" width="100%">

## More

- [upstream/](upstream/) and [upstream_gguf/](upstream_gguf/): the 22 `.blood` files, unmodified. The build checks each one against [UPSTREAM_SHA256.txt](UPSTREAM_SHA256.txt).
- [kernels/](kernels/): the six tuned Metal shader files, the same text that Omega 2.1.7 packs into the program.
- [receipts/](receipts/): the M2 measurements.
- [The 38-second showcase video](https://github.com/drakestapleton/CUDA.blood/blob/main/media/omega_vs_blood.mp4), rendered in Omegese.
- [media/brand/](media/brand/): this page's art, drawn in Omegese ([build.sh](media/brand/src/build.sh)).

<img src="media/brand/header-license.png" alt="" width="100%">

## License and Attribution

MIT License. See [LICENSE](LICENSE) and [NOTICE](NOTICE). The `blood.cpp` architecture and `.blood` sources are by Hemant Kumar ([Heman10x-NGU/blood.cpp](https://github.com/Heman10x-NGU/blood.cpp), MIT), reproduced unmodified at `b725c792` as the benchmark input. Apple, Mac and Metal are trademarks of Apple Inc. Apple.blood is an independent project by Drake Stapleton.

<p align="center"><picture><source media="(prefers-color-scheme: light)" srcset="media/hub/head-apple-light.webp"><source media="(prefers-color-scheme: dark)" srcset="media/hub/head-apple.webp"><img src="media/hub/head-apple.webp" width="100%" alt="Apple.blood: LLMs on Apple Silicon, compiled by Omega. Its drop hops on a chip."></picture></p>

<p align="center"><a href="https://github.com/drakestapleton/cuda.blood">CUDA</a> &nbsp;·&nbsp; <a href="https://github.com/drakestapleton/AMD.blood">AMD</a> &nbsp;·&nbsp; <a href="https://github.com/drakestapleton/Intel.blood">Intel</a> &nbsp;·&nbsp; <b>Apple</b> &nbsp;·&nbsp; <a href="https://github.com/drakestapleton/ARM.blood">ARM</a> &nbsp;·&nbsp; <a href="https://github.com/drakestapleton/x86.blood">x86</a> &nbsp;·&nbsp; <a href="https://github.com/drakestapleton/SPIR.blood">SPIR</a> &nbsp;·&nbsp; <a href="https://github.com/drakestapleton/WebGPU.blood">WebGPU</a><br><a href="https://github.com/drakestapleton">All my projects</a></p>
