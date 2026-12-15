# Emulates the device's prefers-reduced-motion setting in the system specs' Chrome
# (SPEC Shared: 8. Views & UX, Reduced motion). A spec that calls reduce_motion!
# ends with `after { allow_motion! }` so the next spec sees the default.
module MotionPreference
  def reduce_motion!
    page.driver.browser.execute_cdp("Emulation.setEmulatedMedia", media: "", features: [{name: "prefers-reduced-motion", value: "reduce"}])
  end

  def allow_motion!
    page.driver.browser.execute_cdp("Emulation.setEmulatedMedia", media: "", features: [{name: "prefers-reduced-motion", value: ""}])
  end
end
