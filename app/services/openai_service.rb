require 'json'
require 'net/http'
require 'openssl'
require 'timeout'
require 'uri'

class OpenaiService
  DEFAULT_MODEL = 'gpt-6.2-sol'.freeze
  RESPONSES_URL = URI('https://api.openai.com/v1/responses').freeze
  Result = Struct.new(:text, :source, :model, keyword_init: true)

  def initialize(api_key: ENV['OPENAI_API_KEY'], model: ENV['OPENAI_MODEL'], transport: nil)
    @api_key = api_key.to_s.strip
    @model = model.to_s.strip
    @model = DEFAULT_MODEL if @model.empty?
    @transport = transport || method(:post_responses)
  end

  # Keep a text-only return for existing callers; the API uses the result method.
  def chat_completion(messages, user_context = {})
    chat_completion_result(messages, user_context).text
  end

  def chat_completion_result(messages, user_context = {})
    return fallback(messages) if @api_key.empty?

    input = messages.filter_map do |item|
      role = item[:role] || item['role']
      content = item[:content] || item['content']
      { role: role, content: content } if %w[user assistant].include?(role) && content.is_a?(String) && !content.strip.empty?
    end
    return fallback(messages) if input.empty?

    payload = @transport.call({
      model: @model,
      instructions: build_system_prompt(user_context),
      input: input,
      reasoning: { effort: 'low' },
      max_output_tokens: 1400,
      store: false
    })
    extract_result(payload) || fallback(messages)
  rescue JSON::ParserError, Timeout::Error, Net::ProtocolError, SocketError, IOError, SystemCallError,
         OpenSSL::SSL::SSLError, KeyError, TypeError
    fallback(messages)
  end

  private

  def post_responses(payload)
    http = Net::HTTP.new(RESPONSES_URL.host, RESPONSES_URL.port, nil)
    http.use_ssl = true
    http.open_timeout = 4
    http.write_timeout = 4
    http.read_timeout = 12
    http.max_retries = 0
    request = Net::HTTP::Post.new(RESPONSES_URL.request_uri)
    request['Authorization'] = "Bearer #{@api_key}"
    request['Content-Type'] = 'application/json'
    request.body = JSON.generate(payload)

    response = http.request(request)
    JSON.parse(response.body) if response.is_a?(Net::HTTPSuccess)
  end

  def extract_result(payload)
    return unless payload.is_a?(Hash) && payload['status'] == 'completed'

    model = payload['model']
    return unless model.is_a?(String) && (model == @model || model.match?(/\A#{Regexp.escape(@model)}-\d{4}-\d{2}-\d{2}\z/))

    messages = Array(payload['output']).select do |item|
      item.is_a?(Hash) && item['type'] == 'message' && item['role'] == 'assistant'
    end
    blocks = messages.flat_map { |item| Array(item['content']) }.select { |item| item.is_a?(Hash) }
    return if blocks.any? { |item| item['type'] == 'refusal' }

    text = blocks.filter_map do |item|
      item['text'] if item['type'] == 'output_text' && item['text'].is_a?(String)
    end.join("\n").strip
    Result.new(text: text, source: 'openai', model: model) unless text.empty?
  end

  def fallback(messages)
    latest = messages.reverse.find { |item| (item[:role] || item['role']) == 'user' } || {}
    text = fallback_response((latest[:content] || latest['content']).to_s)
    Result.new(text: "ParentChat chưa tạo được câu trả lời. Đây là gợi ý có sẵn: #{text}", source: 'fallback', model: nil)
  end

  def build_system_prompt(user_context)
    location = user_context[:location] || 'Việt Nam'
    children_ages = Array(user_context[:children_ages])
    parenting_goals = Array(user_context[:parenting_goals])

    prompt = <<~PROMPT
      Bạn là trợ lý cung cấp thông tin chung về nuôi dạy con tại #{location}, không phải chuyên gia y tế. 
      
      Thông tin về người dùng:
      - Địa điểm: #{location}
      - Độ tuổi con: #{children_ages.join(', ')} tuổi
      - Mục tiêu nuôi dạy: #{parenting_goals.join(', ')}
      
      Hãy trả lời bằng tiếng Việt, thân thiện và hữu ích. Đưa ra lời khuyên thực tế, 
      phù hợp với văn hóa và điều kiện tại Việt Nam. Nếu cần thiết, gợi ý người dùng 
      tham gia các cộng đồng phụ huynh địa phương hoặc tìm kiếm sự hỗ trợ từ 
      chuyên gia y tế.
      
      Không chẩn đoán, không đề xuất thuốc hoặc liều dùng. Với câu hỏi sức khỏe, hướng người dùng tới chuyên gia y tế có chuyên môn.
    PROMPT

    prompt
  end

  def fallback_response(user_message)
    if user_message.downcase.include?('ngủ')
      "Về vấn đề giấc ngủ của trẻ, tôi khuyên bạn nên tạo thói quen đi ngủ đều đặn và môi trường ngủ thoải mái. Nếu vấn đề kéo dài, nên tham khảo ý kiến bác sĩ nhi khoa."
    elsif user_message.downcase.include?('ăn')
      "Việc ăn uống của trẻ rất quan trọng. Hãy tạo thói quen ăn đều đặn, đa dạng thực phẩm và kiên nhẫn với trẻ. Tham khảo ý kiến chuyên gia dinh dưỡng nếu cần thiết."
    elsif user_message.downcase.include?('học')
      "Việc học của trẻ cần được khuyến khích một cách tích cực. Hãy tạo môi trường học tập vui vẻ và phù hợp với độ tuổi. Khen ngợi những tiến bộ nhỏ của con."
    else
      "Cảm ơn bạn đã chia sẻ. Bạn có thể tham gia thảo luận với các phụ huynh khác trên ParentCircle để chia sẻ kinh nghiệm. Nếu lo ngại về sức khỏe của trẻ, hãy hỏi chuyên gia y tế."
    end
  end
end
