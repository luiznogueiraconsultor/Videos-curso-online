# Videos Curso Online

Pipeline de edição de vídeo por conversa, combinando duas skills de agente de IA:

- **[video-use](https://github.com/browser-use/video-use)** — transcreve, corta silêncios/repetições/vícios de fala, aplica grade de cor, queima legendas e monta a timeline final (`edl.json` → `final.mp4`).
- **[HyperFrames](https://github.com/heygen-com/hyperframes)** — renderiza as animações/overlays (popups de gráficos, imagens, cards de dados) sincronizados com a narração, invocado pelo video-use por baixo dos panos para cada slot de animação.

## Fluxo

1. Você envia os vídeos brutos (anexados no chat ou copiados para `footage/<projeto>/`).
2. Peça a edição (ex: "edita esses takes cortando silêncio e repetição").
3. A skill **video-use** transcreve (ElevenLabs Scribe), propõe uma estratégia de corte, pede sua confirmação e monta o `edl.json`.
4. Para cada animação/overlay pedido (gráfico, imagem de oficina, popup de dado), a skill invoca o **HyperFrames** (`npx hyperframes ...`) em `footage/<projeto>/edit/animations/slot_<id>/`.
5. Tudo é composto e renderizado em `footage/<projeto>/edit/final.mp4`.

## Setup necessário

- `ffmpeg` / `ffprobe` — já instalados no ambiente.
- Node.js 22+ — já disponível (necessário para o HyperFrames).
- Python + `uv` — dependências do video-use já instaladas (`.claude/skills/video-use/.venv`).
- **`ELEVENLABS_API_KEY`** — obrigatório para transcrição. Copie `.claude/skills/video-use/.env.example` para `.env` no mesmo diretório e cole sua chave (nunca commitar esse arquivo).

## Estrutura

```
.claude/skills/
├── video-use/            ← skill de corte/edição (transcrição, EDL, render, subtítulos)
├── hyperframes/           ← skill "roteador" do HyperFrames (ler primeiro para animações)
├── hyperframes-core/       ← contrato de composição HTML
├── hyperframes-animation/  ← técnicas de animação/motion
├── hyperframes-creative/   ← direção de arte, paletas, narrativa
├── hyperframes-keyframes/  ← keyframes seek-safe (GSAP/CSS/WAAPI)
├── hyperframes-registry/   ← blocos/componentes prontos
├── media-use/              ← BGM, SFX, imagens, TTS, cor
└── motion-graphics/        ← peças curtas motion-first (stat/gráfico/logo)
footage/                    ← vídeos brutos + saídas de edição (não versionado)
```

## Uso

Basta enviar os vídeos e descrever o resultado desejado no chat — as skills tratam o resto (perguntas de esclarecimento, proposta de estratégia, execução, auto-avaliação antes de entregar o resultado).
