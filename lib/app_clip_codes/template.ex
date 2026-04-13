defmodule AppClipCodes.Template do
  @moduledoc """
  App Clip Code template management.
  """

  alias AppClipCodes.Client

  @doc """
  Lists all available App Clip Code templates.
  """
  @spec list(keyword()) :: {:ok, [map()]} | {:error, term()}
  def list(opts) do
    token = Keyword.fetch!(opts, :token)
    Client.get(AppClipCodes.app_clip_code_templates_url(), token: token)
  end

  @doc """
  Gets a specific template by ID.
  """
  @spec get(String.t(), keyword()) :: {:ok, map()} | {:error, term()}
  def get(template_id, opts) do
    token = Keyword.fetch!(opts, :token)
    Client.get("#{AppClipCodes.app_clip_code_templates_url()}/#{template_id}", token: token)
  end
end
