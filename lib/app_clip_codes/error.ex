defmodule AppClipCodes.Error do
  @moduledoc """
  Error types and handling for App Clip Codes API.
  """

  defexception [:message, :status, :details]

  @type t :: %__MODULE__{
    message: String.t(),
    status: integer() | nil,
    details: map() | nil
  }

  @impl true
  def exception(%{message: message, status: status, details: details}) do
    %__MODULE__{message: message, status: status, details: details}
  end

  @impl true
  def message(%__MODULE__{message: message, status: nil}), do: message
  def message(%__MODULE__{message: message, status: status}) do
    "[HTTP #{status}] #{message}"
  end
end
