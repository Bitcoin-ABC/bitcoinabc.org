# Copyright (c) 2026 The Bitcoin developers
# Distributed under the MIT software license, see the accompanying
# file COPYING or http://www.opensource.org/licenses/mit-license.php.

# Override jekyll-strapi-4's strapi_request to keep the Strapi v4
# `attributes` response shape while the CMS runs Strapi 5.
require "net/http"
require "json"
require "ostruct"

def strapi_request(url)
  uri = URI(url)
  headers = {
    "Strapi-Response-Format" => "v4",
  }
  strapi_token = ENV["STRAPI_TOKEN"]
  if strapi_token.nil?
    Jekyll.logger.info "STRAPI_TOKEN not set, non Authenticated request."
  else
    headers["Authorization"] = "Bearer #{strapi_token}"
  end
  Jekyll.logger.info "Jekyll StrapiHTTP:",
                     "Fetching entries from #{uri} using headers: #{headers.keys}"
  response = Net::HTTP.get_response(uri, headers)

  if response.code == "200"
    JSON.parse(response.body, object_class: OpenStruct)
  elsif response.code == "401"
    raise "The Strapi server sent a error with the following status: 401. Please make sure that your credentials are correct or that you have access to the API."
  elsif response.code == "403"
    raise "The Strapi server sent a error with the following status: 403. Please provide STRAPI_TOKEN or allow public access for find and findOne actions."
  elsif response.code == "404"
    raise "The Strapi server sent a error with the following status: 404. Please make sure that name of your collection is correct."
  else
    raise "The Strapi server sent a error with the following status: #{response.code}. Please make sure it is correctly running."
  end
end
