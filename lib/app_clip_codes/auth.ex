defmodule AppClipCodes.Auth do
  @moduledoc """
  JWT token generation for App Store Connect API authentication.

  App Clip Codes uses the App Store Connect API which requires JWT tokens
  for authentication. This module handles token generation with the
  proper claims and signature.
  """

  alias JOSE.{JWK, JWS, JWT}

  @typedoc """
  Issuer ID from App Store Connect (Team ID or App Store Connect API Issuer ID)
  """
  @type issuer_id :: String.t()

  @typedoc """
  Key ID for the private key generated in App Store Connect
  """
  @type key_id :: String.t()

  @typedoc """
  Private key in PEM format
  """
  @type private_key :: String.t()

  @doc """
  Generates a JWT token for App Store Connect API authentication.

  The token expires after 20 minutes (1200 seconds) as per Apple's
  maximum allowed expiration for App Store Connect API.

  ## Parameters

  - `issuer_id`: Your App Store Connect Issuer ID
  - `key_id`: Your private key ID
  - `private_key`: Your private key in PEM format

  ## Example

      private_key = File.read!("AuthKey.p8")
      token = AppClipCodes.Auth.generate_token(
        "57246542-96fe-1a63-e053-0824d011072a",
        "2Y9R4HXF34",
        private_key
      )

  ## More Info

  - [Generating Tokens](https://developer.apple.com/documentation/appstoreconnectapi/generating_tokens_for_api_requests)
  """
  @spec generate_token(issuer_id(), key_id(), private_key()) :: String.t()
  def generate_token(issuer_id, key_id, private_key)
      when is_binary(issuer_id) and is_binary(key_id) and is_binary(private_key) do
    issued_at = System.system_time(:second)
    # App Store Connect tokens expire after 20 minutes maximum
    expires_at = issued_at + 1200

    header = %{
      "alg" => "ES256",
      "kid" => key_id,
      "typ" => "JWT"
    }

    claims = %{
      "iss" => issuer_id,
      "iat" => issued_at,
      "exp" => expires_at,
      "aud" => "appstoreconnect-v1"
    }

    jwk = JWK.from_pem(private_key)
    jws = JWS.from_map(header)
    jwt = JWT.from_map(claims)

    {_, token} = JWT.sign(jwk, jws, jwt) |> JWS.compact()
    token
  end

  @doc """
  Generates a token with additional claims for specific bundle ID.

  This can be used when you need to specify which app/bundle the token
  is being generated for.
  """
  @spec generate_token(issuer_id(), key_id(), private_key(), keyword()) :: String.t()
  def generate_token(issuer_id, key_id, private_key, opts)
      when is_binary(issuer_id) and is_binary(key_id) and is_binary(private_key) do
    issued_at = System.system_time(:second)
    expires_at = issued_at + 1200

    header = %{
      "alg" => "ES256",
      "kid" => key_id,
      "typ" => "JWT"
    }

    base_claims = %{
      "iss" => issuer_id,
      "iat" => issued_at,
      "exp" => expires_at,
      "aud" => "appstoreconnect-v1"
    }

    # Add optional bundle ID claim
    claims =
      case opts[:bundle_id] do
        nil -> base_claims
        bundle_id when is_binary(bundle_id) -> Map.put(base_claims, "bid", bundle_id)
      end

    jwk = JWK.from_pem(private_key)
    jws = JWS.from_map(header)
    jwt = JWT.from_map(claims)

    {_, token} = JWT.sign(jwk, jws, jwt) |> JWS.compact()
    token
  end
end
