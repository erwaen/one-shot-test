class ApprovalSerializer
  def initialize(record)
    @record = record
  end

  def as_json
    {
      data: {
        id: @record.id.to_s,
        type: "approval",
        attributes: {
          step: @record.step,
          notes: @record.notes,
          approver_id: @record.approver_id,
          time_off_request_id: @record.time_off_request_id,
          created_at: @record.created_at
        }
      }
    }
  end
end
