[
  ['runner-1', ['linux', 'build']],
  ['runner-2', ['linux', 'test']]
].each do |desc, tags|
  r = Ci::Runner.find_by(description: desc)
  unless r
    r = Ci::Runner.create!(
      runner_type: :instance_type,
      description: desc,
      tag_list: tags,
      run_untagged: true,
      registration_type: :authenticated_user
    )
  end
  puts "#{desc}=#{r.token}"
end
