{
  title: "Expert task API connector",

  connection: {
    fields: [
      {
        name: "x_auth_token",
        label: "X-Auth token",
        hint: "A X-Auth API token that was given by an expert.",
        optional: false,
        control_type: "password",
      },
      {
        name: "hostname",
        label: "Hostname",
        hint: "The hostname of your API.",
        optional: false,
        control_type: "subdomain",
        url: ".amazonaws.com"
      }
    ],

    authorization: {
      type: "custom_auth",

      apply: lambda do |connection|
        headers("x-auth": connection["x_auth_token"])
      end,
      detect_on: [401, 403]
    },

    base_uri: lambda do |connection|
      "https://#{connection["hostname"]}.amazonaws.com"
    end
  },
  
  test: lambda do |connection|
    get("/academy/dataset1").params("level": "2")
    .after_error_response(/.*/) do |code, body, header, message|
      error("#{message}: #{body}")
    end
  end,
  
  object_definitions: {
    dataset_level2_format:{
      fields: lambda do |connection, config_fields, object_definitions| [
        name: "Array",
        type: "array",
        of: "object",
        properties: [
          {
            name: "level1_fk",
            type: "integer",
            label: "Level 1 Foreign Key"
          },
          {
            name: "level2_name",
            type: "string",
            label: "Level 2 Name"
          },
          {
            name: "level3_items",
            type: "array",
            of: "object",
            label: "Level 3 Items",
            properties: [
              {
                name: "level3_name",
                type: "string",
                label: "Level 3 Name"
              }
            ]
          }
        ]
      ]
    end
    },
    
    dataset_level1_format: {
      fields: lambda do |connection, config_fields, object_definitions| [
        name: "Array",
        type: "array",
        of: "object",
        properties: [
          {
            name: "level1",
            type: "integer",
            label: "Level 1 number"
          },
          {
            name: "name",
            type: "string",
            label: "Level 1 name"
          }
        ]
      ]
    end
    },
    
    dynamic_dataset_format: {
      fields: lambda do |connection, config_fields, object_definitions| 
        if config_fields["dataset"] == "1"
          object_definitions["dataset_level1_format"]
         elsif config_fields["dataset"] == "2"
          object_definitions["dataset_level2_format"]
        end
     end
    }
  },
  
  pick_lists: {
    dataset_levels: lambda do
        [
          ["Level 1", "1"],
          ["Level 2", "2"]
        ]
    end
  },
  
  actions: {
    get_data_action_part1: {
      title: "Get level 1 dataset",
      subtitle: "Gets an array of objects in JSON format",
      description: lambda do 
        "Get <span class='provider'>level 1</span> dataset from <span class='provider'>API</span>"
      end,
      
      execute: lambda do |connection, input, extended_input_schema, extended_output_schema, continue|   
        {
          "Array": get("/academy/dataset1", input)
            .params(level: "1")
            .after_error_response(/.*/) do |code, body, header, message|
               error("#{message}: #{body}")
            end 
        }
      end,
      
      output_fields: lambda do |object_definitions, connection, config_fields|
        object_definitions["dataset_level1_format"]
      end,
      
      sample_output: lambda do |connection, input|
        object_definitions["dataset_level1_format"]
      end,
      
      summarize_output: ["Array"],
      
      max_retries: 3,
      
      retry_on_response: [/5\d{2}/, 408, 429]
    },
    
    get_complex_data_action_part1: {
      title: "Get level 2 dataset",
      subtitle: "Gets an array of complex objects in JSON format",
      description: lambda do 
        "Get <span class='provider'>level 2</span> dataset from <span class='provider'>API</span>"
      end,
      
      execute: lambda do |connection, input, extended_input_schema, extended_output_schema, continue|   
        {
          "Array": get("/academy/dataset1", input)
            .params(level: "2")
            .after_error_response(/.*/) do |code, body, header, message|
                error("#{message}: #{body}")
             end 
        }
      end,
      
      output_fields: lambda do |object_definitions, connection, config_fields|
        object_definitions["dataset_level2_format"]
      end,
      
      sample_output: lambda do |connection, input|
        object_definitions["dataset_level2_format"]
      end,
      
      summarize_output: ["Array"],
      
      max_retries: 3,
      
      retry_on_response: [/5\d{2}/, 408, 429]
    },
  
    get_dataset_dynamic_action: {
      title: "Get dataset",
      subtitle: "Gets an array of objects in JSON format of the selected level",
      description: lambda do |input, picklist_label|
          "Get <span class='provider'>#{picklist_label["dataset"] || "" } </span> dataset from <span class='provider'>API</span>"
      end,
      
      config_fields: [
        {
          name: "dataset",
          label: "Dataset Level",
          control_type: 'select',
          pick_list: "dataset_levels",
          optional: false
        }
      ],
      
      execute: lambda do |connection, input, extended_input_schema, extended_output_schema, continue|   
        {
          "Array": get("/academy/dataset1")
              .params(level: input["dataset"])
              .after_error_response(/.*/) do |code, body, header, message|
                error("#{message}: #{body}")
              end 
        }
      end,
      
      output_fields: lambda do |object_definitions, connection, config_fields|
        object_definitions["dynamic_dataset_format"]
      end,
      
      sample_output: lambda do |connection, input|
        object_definitions["dynamic_dataset_format"]
      end,
      
      summarize_output: ["Array"],
      
      max_retries: 3,
      
      retry_on_response: [/5\d{2}/, 408, 429]
    }
  }
}
