class TimeOffRequestSerializer
  def initialize(record)
    @record = record
  end

  def as_json
    {
      data: {
        id: @record.id.to_s,
        type: "time_off_request",
        attributes: {
          start_date: @record.start_date,
          end_date: @record.end_date,
          status: @record.status,
          business_days: @record.business_days,
          notes: @record.notes,
          user_id: @record.user_id,
          time_off_type_id: @record.time_off_type_id,
          created_at: @record.created_at,
          updated_at: @record.updated_at
        }
      }
    }
  end
end
