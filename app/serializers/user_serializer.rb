class UserSerializer
  def initialize(record)
    @record = record
  end

  def as_json
    {
      data: {
        id: @record.id.to_s,
        type: "user",
        attributes: {
          email: @record.email,
          first_name: @record.first_name,
          last_name: @record.last_name,
          full_name: @record.full_name,
          role: @record.role,
          vacation_days_per_year: @record.vacation_days_per_year,
          department_id: @record.department_id,
          manager_id: @record.manager_id
        }
      }
    }
  end
end
