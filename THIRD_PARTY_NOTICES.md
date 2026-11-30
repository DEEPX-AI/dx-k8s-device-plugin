# Third-Party Notices

`dx-device-plugin` is a statically linked Go binary that includes the Go modules below.

The container image is the authoritative record: the license text and `NOTICE` file of every linked module, at the
exact version built, are in `/usr/share/doc/dx-device-plugin/third_party/`. They are collected at image build time
with [go-licenses](https://github.com/google/go-licenses) (see `Dockerfile`), and the build fails if a dependency
brings in a license type other than Apache-2.0, BSD or MIT. The table below is maintained by hand; update it when a
module is added or removed. Module versions are in [`go.mod`](./go.mod).

| Module | License |
|---|---|
| github.com/matttproud/golang_protobuf_extensions | Apache-2.0 (with NOTICE) |
| github.com/prometheus/client_golang | Apache-2.0 (with NOTICE) |
| github.com/prometheus/client_model | Apache-2.0 (with NOTICE) |
| github.com/prometheus/common | Apache-2.0 (with NOTICE) |
| github.com/prometheus/procfs | Apache-2.0 (with NOTICE) |
| google.golang.org/genproto/googleapis/rpc | Apache-2.0 |
| google.golang.org/grpc | Apache-2.0 (with NOTICE) |
| k8s.io/kubelet | Apache-2.0 |
| github.com/fsnotify/fsnotify | BSD-3-Clause |
| github.com/gogo/protobuf | BSD-3-Clause |
| github.com/golang/protobuf | BSD-3-Clause |
| github.com/prometheus/common/internal/bitbucket.org/ww/goautoneg | BSD-3-Clause |
| golang.org/x/net | BSD-3-Clause |
| golang.org/x/sys | BSD-3-Clause |
| golang.org/x/text | BSD-3-Clause |
| google.golang.org/protobuf | BSD-3-Clause |
| Go standard library and runtime | BSD-3-Clause |
| github.com/beorn7/perks | MIT |
| github.com/cespare/xxhash/v2 | MIT |

To list them from source:

```bash
go install github.com/google/go-licenses@v1.6.0
go-licenses report ./cmd/dx-device-plugin
```

The base image (`ubuntu:24.04`) contains Ubuntu packages under their own licenses; their copyright files are in
`/usr/share/doc/` of the image.
