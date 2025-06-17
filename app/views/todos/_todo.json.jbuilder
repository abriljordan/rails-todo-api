json.extract! todo, :id, :title, :description, :completed, :created_at, :updated_at
json.user do
  json.id todo.user.id
  json.email todo.user.email_address
end 