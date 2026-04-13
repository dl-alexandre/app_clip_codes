defmodule AppClipCodes do
  @moduledoc """
  Elixir client for the Apple App Clip Codes API.

  ## Overview

  App Clip Codes allow users to quickly discover and use your App Clip
  through NFC or QR codes. This library provides:

  - Token generation for App Store Connect API authentication
  - NFC code generation and management
  - QR code generation and management
  - Template management for code styling
  - Validation and metadata retrieval

  ## Authentication

  All API requests require a JWT token generated with your App Store Connect
  API credentials:

  ```elixir
  token = AppClipCodes.Auth.generate_token(
    issuer_id: "YOUR_ISSUER_ID",
    key_id: "YOUR_KEY_ID",
    private_key: private_key_content
  )
  ```

  ## Usage

  ```elixir
  # Generate an NFC code
  {:ok, nfc_code} = AppClipCodes.NFC.generate(
    app_id: "1234567890",
    url: "https://example.com/clip",
    token: token
  )

  # Generate a QR code
  {:ok, qr_code} = AppClipCodes.QR.generate(
    app_id: "1234567890", 
    url: "https://example.com/clip",
    token: token,
    style: "compact" # or "expanded"
  )

  # List available templates
  {:ok, templates} = AppClipCodes.Template.list(token: token)
  ```

  ## Configuration

  Add to your `config/runtime.exs`:

  ```elixir
  config :app_clip_codes,
    issuer_id: System.get_env("APP_STORE_CONNECT_ISSUER_ID"),
    key_id: System.get_env("APP_STORE_CONNECT_KEY_ID"),
    private_key: System.get_env("APP_STORE_CONNECT_PRIVATE_KEY")
  ```

  ## Resources

  - [App Clip Codes Documentation](https://developer.apple.com/documentation/appclipcodes)
  - [App Store Connect API](https://developer.apple.com/documentation/appstoreconnectapi)
  """

  alias AppClipCodes.Auth

  @doc """
  Returns the base URL for App Store Connect API.
  """
  @spec api_url() :: String.t()
  def api_url, do: "https://api.appstoreconnect.apple.com/v1"

  @doc """
  Returns the URL for App Clip Codes endpoint.
  """
  @spec app_clip_codes_url() :: String.t()
  def app_clip_codes_url, do: api_url() <> "/appClipCodes"

  @doc """
  Returns the URL for a specific App Clip Code.
  """
  @spec app_clip_code_url(String.t()) :: String.t()
  def app_clip_code_url(code_id) when is_binary(code_id) do
    app_clip_codes_url() <> "/" <> code_id
  end

  @doc """
  Returns the URL for App Clip Code templates endpoint.
  """
  @spec app_clip_code_templates_url() :: String.t()
  def app_clip_code_templates_url, do: api_url() <> "/appClipCodeTemplates"

  @doc """
  Helper function to generate a token from application config.
  """
  @spec token_from_config() :: {:ok, String.t()} | {:error, term()}
  def token_from_config do
    config = Application.get_all_env(:app_clip_codes)

    case {config[:issuer_id], config[:key_id], config[:private_key]} do
      {nil, _, _} ->
        {:error, :missing_issuer_id}

      {_, nil, _} ->
        {:error, :missing_key_id}

      {_, _, nil} ->
        {:error, :missing_private_key}

      {issuer_id, key_id, private_key} ->
        {:ok, Auth.generate_token(issuer_id, key_id, private_key)}
    end
  end
end
