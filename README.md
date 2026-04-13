# AppClipCodes

Elixir client for the App Clip Codes API.

## Installation

Add to your `mix.exs`:

```elixir
defp deps do
  [
    {:app_clip_codes, "~> 0.1.0"}
  ]
end
```

## Usage

```elixir
# Generate an NFC code
{:ok, nfc_code} = AppClipCodes.generate_nfc(%{
  app_clip_id: "com.example.app.clip",
  url: "https://example.com/clip"
})

# Generate a QR code
{:ok, qr_code} = AppClipCodes.generate_qr(%{
  app_clip_id: "com.example.app.clip",
  url: "https://example.com/clip"
})
```

## Configuration

Add to your `config/runtime.exs`:

```elixir
config :app_clip_codes,
  team_id: System.get_env("APPLE_TEAM_ID"),
  key_id: System.get_env("APP_CLIP_KEY_ID"),
  private_key: System.get_env("APP_CLIP_PRIVATE_KEY")
```

## License

MIT
