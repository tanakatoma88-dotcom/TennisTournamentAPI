using Newtonsoft.Json;

namespace TennisTournamentAPIs.Converters
{
    /// <summary>
    /// Custom Newtonsoft.Json converter that handles conversion of string values to integers.
    /// This allows the API to accept both "drawSize": 64 and "drawSize": "64"
    /// Used with Newtonsoft.Json (installed via AddNewtonsoftJson)
    /// </summary>
    public class NewtonsoftStringToIntConverter : JsonConverter
    {
        public override bool CanConvert(Type objectType)
        {
            return objectType == typeof(int) || objectType == typeof(int?);
        }

        public override object ReadJson(JsonReader reader, Type objectType, object existingValue, JsonSerializer serializer)
        {
            if (reader.TokenType == JsonToken.Null)
            {
                return objectType == typeof(int?) ? null : 0;
            }

            if (reader.TokenType == JsonToken.Integer)
            {
                return Convert.ToInt32(reader.Value);
            }

            if (reader.TokenType == JsonToken.String)
            {
                string stringValue = reader.Value?.ToString();
                
                if (string.IsNullOrWhiteSpace(stringValue))
                {
                    return objectType == typeof(int?) ? null : 0;
                }

                if (int.TryParse(stringValue, out int result))
                {
                    return result;
                }

                throw new JsonSerializationException($"Unable to convert value '{stringValue}' to type int");
            }

            throw new JsonSerializationException($"Unexpected token {reader.TokenType} when parsing integer");
        }

        public override void WriteJson(JsonWriter writer, object value, JsonSerializer serializer)
        {
            if (value == null)
            {
                writer.WriteNull();
            }
            else
            {
                writer.WriteValue((int)value);
            }
        }
    }
}
