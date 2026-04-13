defmodule AppClipCodes.Application do
  @moduledoc false
  use Application

  def start(_type, _args) do
    children = [
      # Add supervised processes here
    ]

    Supervisor.start_link(children, strategy: :one_for_one, name: AppClipCodes.Supervisor)
  end
end
