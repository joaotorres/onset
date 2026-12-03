# Reads the data-version stamp of the element with the given id on the live
# page, the number a screen compares broadcasts against.
module SystemPageVersion
  def page_version(id) = find("##{id}")["data-version"].to_i
end

RSpec.configure { |config| config.include SystemPageVersion, type: :system }
