defmodule ScheduleSpace.Calender.Calender do
    alias ScheduleSpace.Infrastructure.TaskStore
    defstruct events: %{}, total_minutes: 0, time_pointer: 0

    def start_time(%__MODULE__{} = calender, hours24, minutes) when hours24 >= 0 and hours24 < 24 and minutes > 0 and minutes < 60 do
      time_pointer = (hours24 * 60) + minutes

      updated_calender = %{calender | time_pointer: time_pointer}

      {:ok, updated_calender}
    end
    def start_time(%__MODULE__{} = _calender, _hours24, _minutes) do
      {:error, :time_out_of_range}
    end
    def add_event(%__MODULE__{} = calender, %TaskStore{} = store, id) do
        case Map.fetch(store.tasks, id) do
            :error ->
                {:error, :task_not_found}
            {:ok, task} ->
                new_total_minutes = task.estimated_minutes + calender.total_minutes
                new_time_pointer = task.estimated_minutes + calender.time_pointer

                if new_total_minutes > 1440 do
                    {:error, :end_time_out_of_range}
                else
                    updated_task = %{task | start_time: calender.time_pointer, end_time: new_time_pointer}
                    updated_store = %{store | tasks: Map.put(store.tasks, id, updated_task)}
                    updated_calender = %{
                        calender |
                        events: Map.merge(calender.events, %{calender.time_pointer => updated_task, new_time_pointer => updated_task}),
                        total_minutes: new_total_minutes + 1,
                        time_pointer: new_time_pointer + 1
                    }
                    {:ok, updated_calender, updated_store, updated_task}
                end
        end
    end
    def list_events(%__MODULE__{} = calender) do
    calender.events
    |> Map.values()
    |> Enum.sort_by(&(&1.id))
  end
    # def remove_latest_event
end
