defmodule AppClipCodes.NFC do
  @moduledoc """
  NFC code generation and management for App Clips.
  """

  alias AppClipCodes.Client

  @doc """
  Generates an NFC App Clip Code.
  """
  @spec generate(keyword()) :: {:ok, map()} | {:error, term()}
  def generate(opts) do
    app_id = Keyword.fetch!(opts, :app_id)
    url = Keyword.fetch!(opts, :url)
    token = Keyword.fetch!(opts, :token)
    template_id = opts[:template_id]
    
    body = %{
      data: %{
        type: "appClipCodes",
        attributes: %{
          type: "NFC",
          url: url
        },
        relationships: %{
          app: %{data: %{type: "apps", id: app_id}},
          template: if(template_id, do: %{data: %{type: "appClipCodeTemplates", id: template_id}})
        }
      }
    } |> Jason.encode!()

    Client.post(AppClipCodes.app_clip_codes_url(), body, token: token)
  end

  @doc """
  Downloads the NFC code payload for physical encoding.
  """
  @spec download(String.t(), keyword()) :: {:ok, binary()} | {:error, term()}
  def download(code_id, opts) do
    token = Keyword.fetch!(opts, :token)
    format = Keyword.get(opts, :format, "payload") # payload, svg, pdf
    
    url = "#{AppClipCodes.app_clip_code_url(code_id)}/download?format=#{format}"
    Client.get(url, token: token)
  end
end
