# Idempotent seed file
puts "Seeding database..."

# Departments
dept_names = [ "Engineering", "Marketing", "Human Resources" ]
departments = dept_names.map do |name|
  Department.find_or_create_by!(name: name)
end
puts "Departments: #{departments.map(&:name).join(', ')}"

# Time Off Types
vacation_type = TimeOffType.find_or_create_by!(name: "Vacation")
sick_type = TimeOffType.find_or_create_by!(name: "Sick Leave")
puts "Time off types: Vacation, Sick Leave"

# Admin
admin = User.find_or_initialize_by(email: "admin@example.com")
admin.assign_attributes(
  first_name: "Admin",
  last_name: "User",
  password: "password123",
  password_confirmation: "password123",
  role: :admin,
  department: departments.first,
  vacation_days_per_year: 20
)
admin.save!
puts "Admin: #{admin.email}"

# Managers
managers = [
  { first_name: "Alice", last_name: "Johnson", email: "alice.manager@example.com", department: departments[0] },
  { first_name: "Bob", last_name: "Williams", email: "bob.manager@example.com", department: departments[1] },
  { first_name: "Carol", last_name: "Davis", email: "carol.manager@example.com", department: departments[2] }
].map do |attrs|
  user = User.find_or_initialize_by(email: attrs[:email])
  user.assign_attributes(
    first_name: attrs[:first_name],
    last_name: attrs[:last_name],
    password: "password123",
    password_confirmation: "password123",
    role: :manager,
    department: attrs[:department],
    vacation_days_per_year: 20
  )
  user.save!
  user
end
puts "Managers: #{managers.map(&:email).join(', ')}"

# Employees (8 total)
employee_data = [
  { first_name: "David", last_name: "Brown", email: "david@example.com", dept_idx: 0 },
  { first_name: "Emma", last_name: "Wilson", email: "emma@example.com", dept_idx: 0 },
  { first_name: "Frank", last_name: "Garcia", email: "frank@example.com", dept_idx: 0 },
  { first_name: "Grace", last_name: "Martinez", email: "grace@example.com", dept_idx: 1 },
  { first_name: "Henry", last_name: "Anderson", email: "henry@example.com", dept_idx: 1 },
  { first_name: "Irene", last_name: "Taylor", email: "irene@example.com", dept_idx: 1 },
  { first_name: "Jack", last_name: "Thomas", email: "jack@example.com", dept_idx: 2 },
  { first_name: "Kate", last_name: "Jackson", email: "kate@example.com", dept_idx: 2 }
]

employees = employee_data.map do |attrs|
  user = User.find_or_initialize_by(email: attrs[:email])
  user.assign_attributes(
    first_name: attrs[:first_name],
    last_name: attrs[:last_name],
    password: "password123",
    password_confirmation: "password123",
    role: :employee,
    department: departments[attrs[:dept_idx]],
    manager: managers[attrs[:dept_idx] < 2 ? attrs[:dept_idx] : 2],
    vacation_days_per_year: 20
  )
  user.save!
  user
end
puts "Employees: #{employees.map(&:first_name).join(', ')}"

# Time Off Requests (idempotent — only create if none exist)
if TimeOffRequest.none?
  today = Date.today

  # Approved past request
  req1 = employees[0].time_off_requests.create!(
    time_off_type: vacation_type,
    start_date: today + 30,
    end_date: today + 32,
    status: :approved,
    notes: "Family vacation"
  )

  # Pending request
  employees[1].time_off_requests.create!(
    time_off_type: vacation_type,
    start_date: today + 14,
    end_date: today + 16,
    status: :pending
  )

  # Denied request
  r = employees[2].time_off_requests.build(
    time_off_type: sick_type,
    start_date: today + 5,
    end_date: today + 6,
    status: :denied
  )
  r.save!(validate: false)

  # Manager approved (awaiting admin)
  r2 = employees[3].time_off_requests.build(
    time_off_type: vacation_type,
    start_date: today + 20,
    end_date: today + 30,
    status: :manager_approved
  )
  r2.save!(validate: false)

  puts "Time off requests seeded"
else
  puts "Time off requests already exist — skipping"
end

puts "Done!"
