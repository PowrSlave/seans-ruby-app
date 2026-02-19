# Use this file to easily define all of your cron jobs.
#
# It's helpful, but not entirely necessary to understand cron before proceeding.
# http://en.wikipedia.org/wiki/Cron

# Example:
#
# set :output, "/path/to/my/cron_log.log"
#
# every 2.hours do
#   command "/usr/bin/some_great_command"
#   runner "MyModel.some_method"
#   rake "some:great:rake:task"
# end
#
# every 4.days do
#   runner "AnotherModel.prune_old_records"
# end

# Learn more: http://github.com/javan/whenever

# Database maintenance tasks that demonstrate ActiveRecord usage
every 1.day, at: '2:00 am' do
  runner "User.connection.execute('ANALYZE users')"
  runner "Product.connection.execute('ANALYZE products')" 
  runner "Client.connection.execute('ANALYZE clients')"
end

every 1.week do
  runner "User.where('created_at < ?', 1.year.ago).find_in_batches { |users| puts users.pluck(:email).join(', ') }"
  runner "Product.where(in_stock: false).find_in_batches { |products| puts products.pluck(:name, :material).inspect }"
end