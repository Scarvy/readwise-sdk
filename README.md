# Readwise SDKs

Unofficial SDKs for [Readwise](https://readwise.io). Each one supports all three Readwise products: Highlights, Reader and Books.

Readwise does not make or support this project.

| Language                                                | Install                    |
| ------------------------------------------------------- | -------------------------- |
| [TypeScript and JavaScript](packages/typescript#readme) | `npm install readwise-sdk` |
| [Swift](packages/swift#readme)                          | Swift Package Manager      |

## How it works

All the SDKs use the same description of the Readwise APIs, [readwise-openapi](https://github.com/Scarvy/readwise-openapi). You can also use it to build a client in another language.

It is in the `spec` folder as a Git submodule, so there is no second copy to keep up to date.

Each SDK generates its types from that file. Its tests fail if an endpoint is missing or a request does not match the description.

## Contributing

Clone the repository with its submodule:

```bash
git clone --recurse-submodules https://github.com/Scarvy/readwise-sdk.git
```

You need [mise](https://mise.jdx.dev), which installs the tools in [`mise.toml`](mise.toml). To work on the Swift SDK, you also need a Mac with Xcode 16 or later.

Run these commands at the top of the repository:

| Command            | What it does                                               |
| ------------------ | ---------------------------------------------------------- |
| `make setup`       | Installs the tools and packages                            |
| `make format`      | Formats the code                                           |
| `make check`       | Runs the linters, tests and builds                         |
| `make generate`    | Generates the types from the spec                          |
| `make update-spec` | Gets the latest readwise-openapi, then generates the types |

To run a command for one language, add its name, such as `make check-swift`. Run `make` to see every command.

To change the API description, open a pull request in [readwise-openapi](https://github.com/Scarvy/readwise-openapi). After it is merged, run `make update-spec` here.

## Releases

Each SDK has its own version and tags:

| SDK        | Tag                 |
| ---------- | ------------------- |
| TypeScript | `typescript-v0.1.2` |
| Swift      | `v0.2.0`            |

Swift Package Manager reads only plain version tags, so those are for Swift. The exceptions are `v0.1.0` and `v0.1.1`, which are TypeScript releases.

## License

[ISC](LICENSE)
