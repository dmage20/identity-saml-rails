class AuthContext
  attr_reader :ial, :aal, :force_authn, :skip_encryption, :requested_attributes, :session

  def initialize(params:, session:, requested_attributes_opts:)
    @session = session
    @aal = get_param(params, :aal, %w[sp 1 2 2-phishing_resistant 2-hspd12]) || "2"
    @ial = get_param(params, :ial, %w[sp 1 2 0 facial-match-preferred facial-match-required step-up]) || "1"
    @ial = prepare_step_up_flow(@ial, @aal)
    @force_authn = get_param(params, :force_authn, %w[true false])
    @skip_encryption = get_param(params, :skip_encryption, %w[true false])
    @requested_attributes = get_param(params, :requested_attributes, requested_attributes_opts) || []
  end

  private

  def get_param(params, key, acceptable_values)
    value = params[key]
    case value
    when String
      value if acceptable_values.include?(value)
    when Array
      value & acceptable_values
    end
  end

  def prepare_step_up_flow(ial, aal)
    if ial == "step-up"
      ial = "1"
      @session[:step_up_enabled] = "true"
      @session[:step_up_aal] = aal if %r{^\d$}.match?(aal)
    else
      @session.delete(:step_up_enabled)
      @session.delete(:step_up_aal)
    end

    ial
  end
end
