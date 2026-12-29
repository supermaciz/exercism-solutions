defmodule CircularBuffer do
  @moduledoc """
  An API to a stateful process that fills and empties a circular buffer
  """

  @type t :: %__MODULE__{
          data: :array.array(),
          read_pos: non_neg_integer(),
          write_pos: non_neg_integer(),
          count: non_neg_integer()
        }
  @enforce_keys [:data]
  defstruct [:data, write_pos: 0, read_pos: 0, count: 0]

  @doc """
  Create a new buffer of a given capacity
  """
  @spec new(capacity :: integer) :: {:ok, pid}
  def new(capacity) do
    Agent.start_link(fn ->
      %__MODULE__{data: :array.new(capacity, default: nil)}
    end)
  end

  @doc """
  Read the oldest entry in the buffer, fail if it is empty
  """
  @spec read(buffer :: pid) :: {:ok, any} | {:error, atom}
  def read(buffer) do
    Agent.get_and_update(buffer, fn
      %__MODULE__{count: 0} = state ->
        {{:error, :empty}, state}

      %__MODULE__{} = state ->
        {{:ok, :array.get(state.read_pos, state.data)},
         %{
           state
           | count: state.count - 1,
             read_pos: Integer.mod(state.read_pos + 1, :array.size(state.data))
         }}
    end)
  end

  @doc """
  Write a new item in the buffer, fail if is full
  """
  @spec write(buffer :: pid, item :: any) :: :ok | {:error, atom}
  def write(buffer, item) do
    Agent.get_and_update(buffer, fn %__MODULE__{} = state ->
      if state.count >= :array.size(state.data) do
        {{:error, :full}, state}
      else
        {:ok,
         %{
           state
           | data: :array.set(state.write_pos, item, state.data),
             write_pos: inc_write_pos(state),
             count: state.count + 1
         }}
      end
    end)
  end

  @doc """
  Write an item in the buffer, overwrite the oldest entry if it is full
  """
  @spec overwrite(buffer :: pid, item :: any) :: :ok
  def overwrite(buffer, item) do
    Agent.get_and_update(buffer, fn %__MODULE__{} = state ->
      new_state = %{
        state
        | data: :array.set(state.write_pos, item, state.data),
          write_pos: inc_write_pos(state)
      }

      if new_state.count < :array.size(new_state.data) do
        {:ok, %{new_state | count: new_state.count + 1}}
      else
        {:ok, %{new_state | read_pos: new_state.write_pos}}
      end
    end)
  end

  @doc """
  Clear the buffer
  """
  @spec clear(buffer :: pid) :: :ok
  def clear(buffer) do
    Agent.update(buffer, fn state -> %{state | count: 0, read_pos: 0, write_pos: 0} end)
  end

  @spec inc_write_pos(t()) :: integer
  defp inc_write_pos(state) do
    Integer.mod(state.write_pos + 1, :array.size(state.data))
  end
end
