# App Store screenshots

The screenshots are produced by code, like the icon. A scripted integration
test ([integration_test/store_media_test.dart](../integration_test/store_media_test.dart))
opens each feature and fills it in; [tool/store_media/capture.py](../tool/store_media/capture.py)
runs it and grabs a screenshot at every `@@SHOT` marker the test prints;
[tool/store_media/compose.py](../tool/store_media/compose.py) puts each capture in
a device frame (or a macOS window) over the icon's violet, under a caption.

```bash
xcrun simctl list devices available            # pick the simulators' UDIDs
xcrun simctl boot <udid>
python3 tool/store_media/capture.py <iphone udid> iphone   # e.g. iPhone 18 Pro Max
python3 tool/store_media/capture.py <ipad udid> ipad       # iPad Pro 13-inch: the handle box in compose.py assumes 2064×2752
python3 tool/store_media/capture.py mac                    # draws a 1040×680 @2x window off screen
python3 tool/store_media/compose.py                        # every device captured
```

`compose.py` needs Python 3 with `pillow` (a throwaway venv is enough:
`python3 -m venv /tmp/sm && /tmp/sm/bin/pip install pillow`, then run it with
`/tmp/sm/bin/python`); it uses the system's SF Pro, so it runs on macOS. The
raw captures go to `build/store_media/<device>/` and the final PNGs to
`assets/store_media/` — `iphone/` (1284 × 2778), `ipad/` (2064 × 2752) and
`mac/` (2880 × 1800, the app in a window over the icon's violet) — which
`.gitignore` leaves out and `pubspec.yaml` does not bundle, so upload them to
App Store Connect from there. There are 10 scenes, the most the App Store
shows: six for the documents (CPF list, state picker, alphanumeric CNPJ,
export menu, validator, pasted JSON), then cron, UUID, Lorem Ipsum and QR
Code. Captions are in `SCREENSHOTS` in `compose.py`; scenes
in the `screenshots` test. `capture.py` also accepts a comma-separated list of
scenes as its last argument.

## Header and search result images

Since iOS 27 the App Store also shows a product page header and a search
result image ("Cabeçalho e resultados de busca" in App Store Connect).
[tool/store_media/creative.py](../tool/store_media/creative.py) draws them in
`assets/store_media/creative/`, with the same `pillow` setup:

| File | Size | Use |
| --- | --- | --- |
| `universal_5244x2950.png` | 16:9, PNG | one image for both placements |
| `header_3840x1646.png` | 21:9 | product page header |
| `search_3840x2560.png` | 3:2 | search result; needs the iPhone captures |

The App Store crops them per device, so everything that must be seen — the
phrase "Pronto para o novo CNPJ" and a card with the Receita Federal's
alphanumeric example — sits inside the safe area of Apple's templates
(`UNIVERSAL`, `HEADER`, `SEARCH` in the script); the floating CPFs and CNPJs
around it may be cut. The search image adds the validator on an iPhone. They
have no alpha channel, which the App Store rejects. Check the crops with the
preview in App Store Connect before saving.
