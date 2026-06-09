class CurrentUser
  def initialize(session)
    @session = session || {}
  end

  def uuid
    @session[:userid]
  end

  def email
    @session[:email]
  end

  def attributes
    JSON.parse(@session[:attributes] || "{}")
  end

  def authenticated?
    uuid.present?
  end

  def self.login!(session, response)
    user_uuid = response.name_id.gsub(/^_/, "")
    session[:userid] = user_uuid
    session[:email] = response.attributes["email"]
    session[:attributes] = response.attributes.to_h.to_json
  end

  def self.logout!(session)
    session.delete(:userid)
    session.delete(:email)
    session.delete(:attributes)
    session.delete(:step_up_enabled)
    session.delete(:step_up_aal)
  end
end
