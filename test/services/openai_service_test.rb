require 'minitest/autorun'
require_relative '../../app/services/openai_service'

class OpenaiServiceTest < Minitest::Test
  USER = [{ role: 'user', content: 'QA: gợi ý góc đọc sách.' }].freeze

  def complete(text: 'Chọn một góc yên tĩnh.', model: 'gpt-6.2-sol')
    {
      'status' => 'completed',
      'model' => model,
      'output' => [
        { 'type' => 'reasoning' },
        { 'type' => 'message', 'role' => 'assistant', 'content' => [{ 'type' => 'output_text', 'text' => text }] }
      ]
    }
  end

  def service(payload, model: nil)
    OpenaiService.new(api_key: 'synthetic-qa-key', model: model, transport: ->(_) { payload })
  end

  def test_provider_request_and_provenance
    captured = nil
    app = OpenaiService.new(api_key: 'synthetic-qa-key', model: nil,
      transport: ->(body) { captured = body; complete(model: 'gpt-6.2-sol-2026-11-18') })

    result = app.chat_completion_result(USER)
    assert_equal 'openai', result.source
    assert_equal 'gpt-6.2-sol-2026-11-18', result.model
    assert_equal 'Chọn một góc yên tĩnh.', result.text
    assert_equal 'gpt-6.2-sol', captured.fetch(:model)
    assert_equal USER, captured.fetch(:input)
    assert_equal({ effort: 'low' }, captured.fetch(:reasoning))
    assert_equal 1400, captured.fetch(:max_output_tokens)
    assert_equal false, captured.fetch(:store)
    refute_includes captured.keys, :temperature
    refute_includes captured.to_s, 'synthetic-qa-key'
  end

  def test_configured_model_and_backward_compatible_text
    app = service(complete(model: 'approved-qa-model'), model: 'approved-qa-model')
    assert_equal 'Chọn một góc yên tĩnh.', app.chat_completion(USER)
  end

  def test_missing_key_does_not_call_provider_and_labels_fallback
    app = OpenaiService.new(api_key: '', transport: ->(_) { flunk 'unexpected provider call' })
    result = app.chat_completion_result([{ 'role' => 'user', 'content' => 'QA: ngủ' }])
    assert_equal 'fallback', result.source
    assert_nil result.model
    assert_includes result.text, 'gợi ý có sẵn'
    assert_includes result.text, 'giấc ngủ'
  end

  def test_unavailable_incomplete_refused_and_wrong_model_do_not_pass_as_ai
    refusal = complete(text: 'Never show this')
    refusal['output'].last['content'].unshift({ 'type' => 'refusal', 'refusal' => 'unavailable' })
    no_text = complete(text: '   ')
    cases = [nil, complete.merge('status' => 'incomplete'), refusal,
      complete(model: 'retired-model'), complete.merge('model' => nil), no_text]
    cases.each do |payload|
      result = service(payload).chat_completion_result(USER)
      assert_equal 'fallback', result.source
      assert_nil result.model
      refute_includes result.text, 'Never show this'
    end
  end

  def test_network_timeout_returns_labeled_fallback
    app = OpenaiService.new(api_key: 'synthetic-qa-key', transport: ->(_) { raise Net::ReadTimeout })
    assert_equal 'fallback', app.chat_completion_result(USER).source
  end

  def test_ignores_invalid_message_roles_and_blank_text
    invalid = [{ role: 'system', content: 'invalid' }, { role: 'user', content: '   ' }]
    app = OpenaiService.new(api_key: 'synthetic-qa-key', transport: ->(_) { flunk 'unexpected provider call' })
    assert_equal 'fallback', app.chat_completion_result(invalid).source
  end
end
