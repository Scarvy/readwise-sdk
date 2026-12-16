# Readwise SDKs

Unofficial SDKs for [Readwise](https://readwise.io). Each one supports all three Readwise products: Highlights, Reader and Books.

Readwise does not make or support this project.

| Language                                                | Install                    |
| ------------------------------------------------------- | -------------------------- |
| [TypeScript and JavaScript](packages/typescript#readme) | `npm install readwise-sdk` |
| [Swift](packages/swift#readme)                          | Swift Package Manager      |

## How it works

All the SDKs use the same description of the Readwise APIs, in [`spec/openapi.yaml`](spec/openapi.yaml). It is a copy of a release of [readwise-openapi](https://github.com/Scarvy/readwise-openapi), which you can use to build a client in another language.

Each SDK generates its types from that file. Its tests fail if an endpoint is missing or a request does not match the description.

## Contributing

Install the tools with [mise](https://mise.jdx.dev), which reads their versions from [`mise.toml`](mise.toml):

```bash
mise install
```

For the Swift SDK, you also need Xcode 16 or later.

Each SDK has its own README with instructions. To change the API description, open a pull request in [readwise-openapi](https://github.com/Scarvy/readwise-openapi).

## Releases

Each SDK has its own version and tags:

| SDK        | Tag                 |
| ---------- | ------------------- |
| TypeScript | `typescript-v0.1.2` |
| Swift      | `v0.2.0`            |

Swift Package Manager reads only plain version tags, so those are for Swift. The exceptions are `v0.1.0` and `v0.1.1`, which are TypeScript releases.

## License

[ISC](LICENSE)
