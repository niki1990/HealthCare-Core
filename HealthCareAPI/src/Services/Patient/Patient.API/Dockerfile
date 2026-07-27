FROM mcr.microsoft.com/dotnet/aspnet:10.0-preview AS base
WORKDIR /app
EXPOSE 8080

FROM mcr.microsoft.com/dotnet/sdk:10.0-preview AS build
WORKDIR /src
COPY ["src/SharedKernel/HealthCare.SharedKernel.csproj", "src/SharedKernel/"]
COPY ["src/Services/Patient/Patient.Domain/HealthCare.Patient.Domain.csproj", "src/Services/Patient/Patient.Domain/"]
COPY ["src/Services/Patient/Patient.Application/HealthCare.Patient.Application.csproj", "src/Services/Patient/Patient.Application/"]
COPY ["src/Services/Patient/Patient.Infrastructure/HealthCare.Patient.Infrastructure.csproj", "src/Services/Patient/Patient.Infrastructure/"]
COPY ["src/Services/Patient/Patient.API/HealthCare.Patient.API.csproj", "src/Services/Patient/Patient.API/"]
RUN dotnet restore "src/Services/Patient/Patient.API/HealthCare.Patient.API.csproj"
COPY . .
WORKDIR "/src/src/Services/Patient/Patient.API"
RUN dotnet build "HealthCare.Patient.API.csproj" -c Release -o /app/build

FROM build AS publish
RUN dotnet publish "HealthCare.Patient.API.csproj" -c Release -o /app/publish /p:UseAppHost=false

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "HealthCare.Patient.API.dll"]
