json.todos @todos do |todo|
  json.partial! "todos/todo", todo: todo
end
 
json.meta do
  json.total_count @todos.count
  json.completed_count @todos.where(completed: true).count
  json.pending_count @todos.where(completed: false).count
end 