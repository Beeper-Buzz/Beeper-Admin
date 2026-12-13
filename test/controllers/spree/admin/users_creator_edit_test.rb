require 'test_helper'

# Admin > Users > edit, Creator Profile fields. Turning a user into a creator with no handle
# used to 500: the refused save re-rendered the edit page, and the Profile panel tried to link
# Hide/Unhide to the empty, unsaved profile that the blank form fields had built.
class Spree::Admin::UsersCreatorEditTest < ActionDispatch::IntegrationTest
  include Warden::Test::Helpers

  BLANK_CREATOR_FIELDS = {
    display_name: '', website: '', bio: '', avatar_url: '', banner_url: '',
    instagram: '', tiktok: '', youtube: '', soundcloud: '', bandcamp: ''
  }.freeze

  setup do
    admin = create(:user)
    admin.spree_roles << Spree::Role.find_or_create_by!(name: 'admin')
    login_as(admin, scope: :spree_user)
    @user = create(:user)
  end

  teardown { Warden.test_reset! }

  def submit(fields)
    put "/admin/users/#{@user.id}", params: {
      user: { email: @user.email, spree_role_ids: [''], password: '', password_confirmation: '' }.merge(fields)
    }
  end

  test 'making a user a creator without a handle shows the error instead of a 500' do
    submit(BLANK_CREATOR_FIELDS.merge(is_creator: '1'))

    assert_response :success
    assert_select '#errorExplanation, .alert-danger, .error', /Display name/i
    assert_not @user.reload.is_creator?
    assert_nil Spree::UserProfile.find_by(user_id: @user.id), 'no empty profile is saved'
  end

  test 'making a user a creator with a handle saves both' do
    submit(BLANK_CREATOR_FIELDS.merge(is_creator: '1', display_name: 'newcreator', bio: 'Makes beats'))

    assert_redirected_to "/admin/users/#{@user.id}/edit"
    @user.reload
    assert @user.is_creator?
    assert_equal 'newcreator', @user.profile.handle
    assert_equal 'Makes beats', @user.profile.bio
  end

  test 'saving a non-creator with the blank creator fields creates no profile' do
    submit(BLANK_CREATOR_FIELDS.merge(is_creator: '0'))

    assert_redirected_to "/admin/users/#{@user.id}/edit"
    assert_nil Spree::UserProfile.find_by(user_id: @user.id)
  end
end
