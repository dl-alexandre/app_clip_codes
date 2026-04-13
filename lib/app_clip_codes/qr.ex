defmodule AppClipCodes.QR do
  @moduledoc """
  QR code generation and management for App Clips.
  """

  alias AppClipCodes.Client

  @doc """
  Generates a QR App Clip Code.
  
  ## Options
  - `:style` - "compact" or "expanded" (default: "expanded")
  """
  @spec generate(keyword()) :: {:ok, map()} | {:error, term()}
  def generate(opts) do
    app_id = Keyword.fetch!(opts, :app_id)
    url = Keyword.fetch!(opts, :url)
    token = Keyword.fetch!(opts, :token)
    style = Keyword.get(opts, :style, "expanded")
    template_id = opts[:template_id]
    
    body = %{
      data: %{
        type: "appClipCodes",
        attributes: %{
          type: "QR",
          url: url,
          style: style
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
  Downloads the QR code image.
  
  ## Options
  - `:format` - "svg", "pdf", or "png" (default: "svg")
  - `:size` - Size in pixels (default: 1000)
  """
  @spec download(String.t(), keyword()) :: {:ok, binary()} | {:error, term()}
  def download(code_id, opts) do
    token = Keyword.fetch!(opts, :token)
    format = Keyword.get(opts, :format, "svg")
    size = Keyword.get(opts, :size, 1000)
    
    url = "#{AppClipCodes.app_clip_code_url(code_id)}/download?format=#{format}&size=#{size}"
    Client.get(url, token: token)
  end
end
