# footage/

Coloque aqui os vídeos brutos que você enviar para edição. Cada projeto de vídeo vive em sua própria subpasta, por exemplo:

```
footage/
└── aula-01-introducao/
    ├── take1.mp4
    ├── take2.mp4
    └── edit/              ← gerado automaticamente pela skill video-use
        ├── takes_packed.md
        ├── edl.json
        ├── master.srt
        ├── animations/
        ├── preview.mp4
        └── final.mp4
```

Os vídeos originais e a pasta `edit/` **não são versionados no git** (arquivos grandes) — apenas esta pasta existe no repositório para indicar a convenção.
