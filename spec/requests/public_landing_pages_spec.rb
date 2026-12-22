require 'rails_helper'

RSpec.describe 'Public::LandingPages', type: :request do
  describe 'GET /lp' do
    let(:inbox) { create(:inbox) }

    before { host! 'lp.example.com' }

    def create_page(custom_config)
      create(:landing_host, hostname: 'lp.example.com', active: true, inbox_id: inbox.id, custom_config: custom_config)
    end

    it 'keeps the timer and shows no offer line by default' do
      create_page({})

      get '/lp'

      expect(response.body).to include('id="countdownTimer"')
      expect(response.body).not_to include('class="offer-text"')
    end

    it 'hides the timer only for the page configured to hide it' do
      create_page({ hide_timer: true })
      create(:landing_host, hostname: 'other.example.com', active: true, inbox_id: inbox.id)

      get '/lp'
      expect(response.body).not_to include('id="countdownTimer"')
      expect(response.body).to include('id="whatsButton"')

      host! 'other.example.com'
      get '/lp'
      expect(response.body).to include('id="countdownTimer"')
    end

    it 'shows the offer line, escaped, above the button' do
      create_page({ offer_text: 'Pernoite R$ 79,90 <b>x</b>' })

      get '/lp'

      expect(response.body).to include("Pernoite R$\u00A079,90 &lt;b&gt;x&lt;/b&gt;")
      expect(response.body.index('class="offer-text"')).to be < response.body.index('id="whatsButton"')
    end
  end
end
