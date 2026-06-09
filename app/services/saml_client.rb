class SamlClient
  def initialize(ial: nil, aal: nil, requested_attributes: [], force_authn: false)
    @settings = build_saml_settings(
      ial: ial,
      aal: aal,
      requested_attributes: requested_attributes,
      force_authn: force_authn
    )
  end

  attr_reader :settings

  def build_login_get_url(skip_encryption: false)
    request = OneLogin::RubySaml::Authrequest.new
    url = request.create(@settings)
    url += "&#{{ skip_encryption: skip_encryption }.to_query}" if skip_encryption
    url
  end

  def build_login_post_data(relay_state:, skip_encryption: false)
    request = OneLogin::RubySaml::Authrequest.new
    post_params = request.create_params(@settings, 'RelayState' => relay_state)
    post_params = post_params.merge(skip_encryption: skip_encryption) if skip_encryption
    
    {
      login_url: @settings.idp_sso_target_url,
      post_params: post_params
    }
  end

  def build_logout_url(user_id)
    logout_settings = @settings.dup
    logout_settings.name_identifier_value = user_id
    OneLogin::RubySaml::Logoutrequest.new.create(logout_settings)
  end

  def parse_logout_response(saml_response_param)
    OneLogin::RubySaml::Logoutresponse.new(saml_response_param, @settings)
  end

  def parse_auth_response(saml_response_param)
    OneLogin::RubySaml::Response.new(saml_response_param, settings: @settings)
  end

  private

  def build_saml_settings(ial: nil, aal: nil, requested_attributes: [], force_authn: false)
    template = File.read(Rails.root.join('config', 'saml_settings.yml'))
    base_config = YAML.safe_load(ERB.new(template).result(binding)).deep_symbolize_keys

    base_config[:authn_context] = [
      ial_authn_context(ial),
      aal_authn_context(aal, ial),
      "http://idmanagement.gov/ns/requested_attributes?ReqAttr=#{requested_attributes.join(',')}",
    ].compact
    base_config[:force_authn] = force_authn

    base_config[:certificate] = saml_sp_certificate
    base_config[:private_key] = saml_sp_private_key

    OneLogin::RubySaml::Settings.new(base_config)
  end

  def ial_authn_context(ial)
    if semantic_ial_values_enabled?
      semantic_ial_values[ial]
    else
      legacy_ial_values[ial]
    end
  end

  def aal_authn_context(aal, _ial)
    case aal
    when '2'
      'http://idmanagement.gov/ns/assurance/aal/2'
    when '2-phishing_resistant'
      'http://idmanagement.gov/ns/assurance/aal/2?phishing_resistant=true'
    when '2-hspd12'
      'http://idmanagement.gov/ns/assurance/aal/2?hspd12=true'
    end
  end

  def saml_sp_certificate
    return @saml_sp_certificate if defined?(@saml_sp_certificate)

    if running_in_prod_env? && !ENV['sp_cert']
      raise NotImplementedError, 'Refusing to use demo cert in production'
    end

    @saml_sp_certificate = ENV['sp_cert'] || File.read(Rails.root.join('config', 'demo_sp.crt'))
  end

  def saml_sp_private_key
    return @saml_sp_private_key if defined?(@saml_sp_private_key)

    if running_in_prod_env? && !ENV['sp_private_key']
      raise NotImplementedError, 'Refusing to use demo private key in production'
    end

    @saml_sp_private_key = ENV['sp_private_key'] || File.read(Rails.root.join('config', 'demo_sp.key'))
  end

  def running_in_prod_env?
    @running_in_prod_env ||= URI.parse(ENV['idp_sso_target_url'] || '').hostname&.match?(/login\.gov/)
  end

  def semantic_ial_values_enabled?
    ENV['semantic_ial_values_enabled'] == 'true'
  end

  def legacy_ial_values
    {
      '0' => 'http://idmanagement.gov/ns/assurance/ial/0',
      '1' => 'http://idmanagement.gov/ns/assurance/ial/1',
      '2' => 'http://idmanagement.gov/ns/assurance/ial/2',
      'facial-match-preferred' => 'http://idmanagement.gov/ns/assurance/ial/2?bio=preferred',
      'facial-match-required' => 'http://idmanagement.gov/ns/assurance/ial/2?bio=required',
    }
  end

  def semantic_ial_values
    {
      '0' => 'http://idmanagement.gov/ns/assurance/ial/0',
      '1' => 'urn:acr.login.gov:auth-only',
      '2' => 'urn:acr.login.gov:verified',
      'facial-match-required' => 'urn:acr.login.gov:verified-facial-match-required',
      'facial-match-preferred' => 'urn:acr.login.gov:verified-facial-match-preferred',
    }
  end
end
