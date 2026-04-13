defmodule AppClipCodes.Client do
  @moduledoc """
  HTTP client for App Store Connect API.
  """

  @doc """
  Makes a GET request to the API.
  """
  @spec get(String.t(), keyword()) :: {:ok, any()} | {:error, term()}
  def get(url, opts) do
    token = Keyword.fetch!(opts, :token)
    
    Req.get(url,
      headers: [
        {"Authorization", "Bearer #{token}"},
        {"Accept", "application/json"}
      ]
    )
    |> handle_response()
  end

  @doc """
  Makes a POST request to the API.
  """
  @spec post(String.t(), String.t(), keyword()) :: {:ok, any()} | {:error, term()}
  def post(url, body, opts) do
    token = Keyword.fetch!(opts, :token)
    
    Req.post(url,
      headers: [
        {"Authorization", "Bearer #{token}"},
        {"Content-Type", "application/json"}
      ],
      body: body
    )
    |> handle_response()
  end

  defp handle_response({:ok, %{status: status, body: body}}) when status in 200..299 do
    {:ok, body}
  end

  defp handle_response({:ok, %{status: status, body: body}}) do
    {:error, %{status: status, body: body}}
  end

  defp handle_response({:error, reason}) do
    {:error, reason}
  end
end
